import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../core/dates/budget_cycle.dart';
import '../../../core/dates/report_period.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../accounts/domain/account.dart';
import '../../budgets/domain/budget.dart';
import '../../people/domain/person.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../../reports/domain/report.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../to_pay/domain/planned_payment.dart';
import '../../transactions/domain/entry_query.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../../transactions/domain/transactions_repository.dart';
import '../../warranties/domain/warranty.dart';

/// Net worth at one moment: the accounts' total and who owed what.
class WorthAt extends Equatable {
  const WorthAt(this.accounts, this.people);

  final AccountsOverview accounts;
  final PeopleOverview people;

  /// With loans counted or not (the Include loans switch, #185).
  Map<Currency, Money> net({required bool loans}) =>
      loans ? people.addedTo(accounts.netWorth) : accounts.netWorth;

  @override
  List<Object?> get props => [accounts, people];
}

/// A past month on Home's card (#186): net worth as it opened and closed.
class PastMonth extends Equatable {
  const PastMonth(this.id, this.opened, this.closed);

  final CycleId id;
  final WorthAt opened;
  final WorthAt closed;

  @override
  List<Object?> get props => [id, opened, closed];
}

class HomeState extends Equatable {
  const HomeState({
    this.overview,
    this.totals,
    this.recent,
    this.budgets,
    this.people,
    this.toPay,
    this.cycle,
    this.current,
    this.past,
    this.firstEntry,
    this.report,
    this.warranties,
    this.recurring,
  });

  final AccountsOverview? overview;

  /// Income and spending in the current budget cycle.
  final PeriodTotals? totals;
  final List<EntryView>? recent;
  final BudgetOverview? budgets;
  final PeopleOverview? people;

  /// What's still to pay, soonest first.
  final List<PlannedPayment>? toPay;

  /// The cycle shown, and the one "now" is in.
  final CycleId? cycle;
  final CycleId? current;

  bool get isCurrent => cycle == current;

  /// The month shown when it isn't the current one, once loaded.
  final PastMonth? past;

  /// When the oldest entry happened: the card goes no further back.
  final DateTime? firstEntry;

  /// The shown month's spending by category, for that section (#204).
  /// Like the two below, not waited for: its section shows once it comes.
  final ReportData? report;

  /// Every warranty, for "Warranties ending soon".
  final List<Warranty>? warranties;

  /// Repeating payments, for that section.
  final List<RecurringRuleView>? recurring;

  /// How many months back the card can go, and how many it is back.
  ({int available, int back}) history(BudgetCycle budgetCycle) {
    int index(CycleId id) => id.year * 12 + id.month;
    final now = current, shown = cycle, first = firstEntry;
    if (now == null || shown == null || first == null) {
      return (available: 0, back: 0);
    }
    return (
      available: (index(now) - index(budgetCycle.idFor(first))).clamp(
        0,
        1 << 20,
      ),
      back: index(now) - index(shown),
    );
  }

  /// Until every card has data, show nothing rather than half a screen.
  bool get loading =>
      overview == null ||
      totals == null ||
      recent == null ||
      budgets == null ||
      people == null ||
      toPay == null;

  HomeState copyWith({
    AccountsOverview? overview,
    PeriodTotals? totals,
    List<EntryView>? recent,
    BudgetOverview? budgets,
    PeopleOverview? people,
    List<PlannedPayment>? toPay,
    CycleId? cycle,
    CycleId? current,
    PastMonth? Function()? past,
    DateTime? Function()? firstEntry,
    ReportData? report,
    List<Warranty>? warranties,
    List<RecurringRuleView>? recurring,
  }) => HomeState(
    overview: overview ?? this.overview,
    totals: totals ?? this.totals,
    recent: recent ?? this.recent,
    budgets: budgets ?? this.budgets,
    people: people ?? this.people,
    toPay: toPay ?? this.toPay,
    cycle: cycle ?? this.cycle,
    current: current ?? this.current,
    past: past != null ? past() : this.past,
    firstEntry: firstEntry != null ? firstEntry() : this.firstEntry,
    report: report ?? this.report,
    warranties: warranties ?? this.warranties,
    recurring: recurring ?? this.recurring,
  );

  @override
  List<Object?> get props => [
    overview,
    totals,
    recent,
    budgets,
    people,
    toPay,
    cycle,
    current,
    past,
    firstEntry,
    report,
    warranties,
    recurring,
  ];
}

/// Home dashboard (spec 3.2 #2): this cycle's spending against its budget,
/// net worth, accounts, what needs attention (budgets, to pay, udhaar)
/// and recent entries. Follows the month-start setting via
/// [BudgetCycleCubit].
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._accounts,
    this._transactions,
    this._budgets,
    this._people,
    this._toPay,
    this._reports,
    this._warranties,
    this._recurring,
    this._cycle,
    this._currency,
  ) : super(const HomeState());

  final AccountsRepository _accounts;
  final TransactionsRepository _transactions;
  final BudgetsRepository _budgets;
  final PeopleRepository _people;
  final ToPayRepository _toPay;
  final ReportsRepository _reports;
  final WarrantiesRepository _warranties;
  final RecurringRepository _recurring;
  final BudgetCycleCubit _cycle;
  final CurrencyCubit _currency;

  static const int recentCount = 5;

  final List<StreamSubscription<void>> _subs = [];
  final List<StreamSubscription<void>> _cycleSubs = [];

  void start({DateTime Function() now = DateTime.now}) {
    _subs
      ..add(
        _accounts.watchOverview().listen(
          (o) => emit(state.copyWith(overview: o)),
        ),
      )
      ..add(
        _transactions
            .watch(const EntryQuery(limit: recentCount))
            .listen(
              (p) => emit(
                state.copyWith(recent: p.items.take(recentCount).toList()),
              ),
            ),
      )
      ..add(
        _people.watchOverview().listen((p) => emit(state.copyWith(people: p))),
      )
      ..add(_toPay.watchOpen().listen((o) => emit(state.copyWith(toPay: o))))
      ..add(
        _warranties.watchAll().listen(
          (w) => emit(state.copyWith(warranties: w)),
        ),
      )
      ..add(
        _recurring.watchAll().listen((r) => emit(state.copyWith(recurring: r))),
      )
      ..add(
        _transactions.watchSpan().listen(
          (s) => emit(state.copyWith(firstEntry: () => s?.first)),
        ),
      )
      ..add(_cycle.stream.listen((c) => _showCurrent(c, now())))
      // Budgets are read in the home currency: follow it when it changes.
      ..add(
        _currency.stream.listen((_) {
          if (state.cycle case final id?) _watchCycle(_cycle.state, id);
        }),
      );
    _showCurrent(_cycle.state, now());
  }

  void _showCurrent(BudgetCycle cycle, DateTime now) {
    final id = cycle.idFor(now);
    emit(state.copyWith(current: id));
    _watchCycle(cycle, id);
  }

  /// Steps back (−) or forward (+) through cycles, never past the current
  /// one nor before the oldest entry's.
  void step(int steps) {
    final h = state.history(_cycle.state);
    if (h.back - steps < 0 || h.back - steps > h.available) return;
    var id = state.cycle!;
    for (var i = 0; i < steps.abs(); i++) {
      id = steps > 0 ? id.next : id.previous;
    }
    _watchCycle(_cycle.state, id);
  }

  /// Back to the current cycle.
  void showCurrent() => _watchCycle(_cycle.state, state.current!);

  /// Totals and budgets for cycle [id].
  void _watchCycle(BudgetCycle cycle, CycleId id) {
    for (final s in _cycleSubs) {
      s.cancel();
    }
    _cycleSubs.clear();
    emit(state.copyWith(cycle: id, past: () => null));
    if (id != state.current) {
      final range = cycle.rangeOf(id);
      Stream<WorthAt> worth(DateTime before) => _accounts
          .watchOverview(before: before)
          .combineLatest(_people.watchOverview(before: before), WorthAt.new);
      _cycleSubs.add(
        worth(range.start)
            .combineLatest(worth(range.end), (o, c) => PastMonth(id, o, c))
            .listen((p) => emit(state.copyWith(past: () => p))),
      );
    }
    _cycleSubs
      ..add(
        _transactions
            .watchTotals(cycle.rangeOf(id))
            .listen((t) => emit(state.copyWith(totals: t))),
      )
      ..add(
        _budgets
            .watch(id, cycle, _currency.state)
            .listen((b) => emit(state.copyWith(budgets: b))),
      )
      ..add(
        _reports
            .watch(
              ReportQuery(
                period: ReportPeriod.month(cycle.rangeOf(id).start),
                cycle: cycle,
                currency: _currency.state,
              ),
            )
            .listen((r) => emit(state.copyWith(report: r))),
      );
  }

  @override
  Future<void> close() async {
    for (final s in [..._subs, ..._cycleSubs]) {
      await s.cancel();
    }
    return super.close();
  }
}

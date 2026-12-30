import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/paged_scroll_listener.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/watch.dart';
import '../../security/presentation/reveal_balances.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../transactions/domain/entry_query.dart';
import '../../transactions/presentation/form/entry_editor_screen.dart';
import '../../transactions/presentation/list/entry_list.dart';
import '../../transactions/presentation/list/filter_bar.dart';
import '../../transactions/presentation/list/kind_pills.dart';
import '../../transactions/presentation/list/transaction_list_bloc.dart';
import '../../transactions/presentation/widgets/entry_tile.dart';
import '../domain/account.dart';
import 'account_badge.dart';
import 'account_form_cubit.dart';
import 'account_form_screen.dart';
import 'account_report.dart';
import '../../../core/widgets/fit_end.dart';
import '../../../core/widgets/pick_month.dart';
import '../../../core/widgets/period_navigator.dart';
import '../../../core/widgets/month_swipe.dart';
import '../../../core/money/money_format.dart';
import '../../../core/dates/budget_cycle.dart';

/// One account's statement (DECISIONS #166), a month at a time (#193):
/// the card steps through months (arrows, a swipe, or the month's name),
/// with the balance and this month's money in and out, or an earlier
/// month's closing balance, what it opened at and its in and out. Below,
/// that month's entries, each with the balance after it, sorted and
/// filtered like the Transactions tab. Share sends its statement as a PDF
/// (#181); the pencil edits the account.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Watch<AccountStatement?>(
      () => getIt<AccountsRepository>().watchStatement(id),
      sourceKey: id,
      builder: (context, s) => s == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : BlocProvider(
              create: (context) {
                final cycle = context.read<BudgetCycleCubit>().state;
                return getIt<TransactionListBloc>()..add(
                  ListStarted(
                    EntryQuery(
                      accountIds: {id},
                      range: cycle.rangeOf(cycle.idFor(DateTime.now())),
                    ),
                  ),
                );
              },
              child: _AccountView(s),
            ),
    );
  }
}

class _AccountView extends StatefulWidget {
  const _AccountView(this.statement);

  final AccountStatement statement;

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  /// The month shown; null follows the current one.
  CycleId? _shown;

  BudgetCycle get _cycle => context.read<BudgetCycleCubit>().state;
  CycleId get _current => _cycle.idFor(DateTime.now());

  /// From the month of the oldest entry to this one.
  CycleId get _first {
    final at = widget.statement.firstAt;
    final first = at == null ? _current : _cycle.idFor(at.toLocal());
    return first.compareTo(_current) < 0 ? first : _current;
  }

  static int _index(CycleId id) => id.year * 12 + id.month;

  void _show(CycleId id) {
    setState(() => _shown = id == _current ? null : id);
    final bloc = context.read<TransactionListBloc>();
    bloc.add(
      FiltersChanged(bloc.state.query.copyWith(range: _cycle.rangeOf(id))),
    );
  }

  void _step(int steps) {
    var id = _shown ?? _current;
    for (var i = 0; i < steps.abs(); i++) {
      id = steps > 0 ? id.next : id.previous;
    }
    if (id.compareTo(_first) < 0 || id.compareTo(_current) > 0) return;
    _show(id);
  }

  void _arrow(int steps) {
    reportMonthChange('account', 'arrow');
    _step(steps);
  }

  Future<void> _pick() async {
    final picked = await pickMonth(
      context,
      cycle: _cycle,
      first: _first,
      last: _current,
      selected: _shown ?? _current,
    );
    if (picked != null && mounted) {
      reportMonthChange('account', 'pick');
      _show(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statement = widget.statement;
    final l = context.l10n;
    final a = statement.account;
    final cycle = context.watch<BudgetCycleCubit>().state;
    final current = cycle.idFor(DateTime.now());
    final shown = _shown ?? current;
    final available = (_index(current) - _index(_first)).clamp(0, 1 << 20);
    final back = _index(current) - _index(shown);
    final state = context.watch<TransactionListBloc>().state;
    final bloc = context.read<TransactionListBloc>();
    final masked = context.watch<HideBalanceCubit>().state.masked;
    final q = state.query;
    void filter(EntryQuery next) => bloc.add(FiltersChanged(next));

    return PagedScrollListener(
      onNearEnd: () => bloc.add(const MoreRequested()),
      child: PageScaffold(
        title: a.name,
        subtitle: [
          context.accountTypeName(a.type),
          a.currency.code,
        ].join(' · '),
        // The eye as on Home: balances shown or hidden for the session.
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (statement.moves.isNotEmpty || !a.openingBalance.isZero) ...[
              HeaderButton(
                key: const Key('shareAccount'),
                icon: AppIcons.share,
                tooltip: l.shareReport,
                onPressed: () => showAccountReportSheet(
                  context,
                  statement,
                  // An earlier month starts the sheet on it.
                  month: back > 0 ? cycle.rangeOf(shown) : null,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
            ],
            const BalanceEyeButton(buttonKey: Key('accountEye')),
            const SizedBox(width: AppSpacing.s),
            HeaderButton(
              key: const Key('editAccount'),
              icon: AppIcons.edit,
              tooltip: l.editAccount,
              onPressed: () async {
                final done = await context.push<AccountFormStatus>(
                  Routes.accountForm,
                  extra: AccountFormArgs(account: a),
                );
                // Archived: back to the list, where it now sits under Archived.
                if (done == AccountFormStatus.archived && context.mounted) {
                  context.pop();
                }
              },
            ),
          ],
        ),
        // Add an entry here without leaving the history (#227, picked B):
        // Add opens over this page, so saving comes back to the same spot.
        bottom: a.isArchived
            ? null
            : Center(
                child: FilledButton.icon(
                  key: const Key('addInAccount'),
                  onPressed: () => EntryEditor.inAccount(context, a.id),
                  // A pill that fits its label, not the full-width page action.
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 50),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.l,
                    ),
                  ),
                  icon: const Icon(AppIcons.add, size: 20),
                  label: Text(
                    a.name.characters.length <= 18
                        ? l.addToAccount(a.name)
                        : l.addHere,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            sliver: SliverToBoxAdapter(
              child: MonthSwipe(
                available: available,
                back: back,
                onStep: _step,
                onBackToNow: () => _show(current),
                where: 'account',
                child: _BalanceCard(
                  statement,
                  masked: masked,
                  month: shown,
                  isCurrent: back == 0,
                  onPrevious: back < available ? () => _arrow(-1) : null,
                  onNext: back > 0 ? () => _arrow(1) : null,
                  onPick: available > 0 ? _pick : null,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                key: const Key('accountKinds'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.m,
                  AppSpacing.page,
                  0,
                ),
                children: [
                  SortPill(query: q, onChanged: filter),
                  const SizedBox(width: AppSpacing.s),
                  ...kindPills(context, q, filter),
                ],
              ),
            ),
          ),
          if (state.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: AppIcons.transactions.filled,
                title: q.hasFilters || EntryKind.of(q) != EntryKind.all
                    ? l.noMatches
                    : l.noTransactions,
                message: l.noMatchesBody,
              ),
            )
          else
            EntryListSlivers(
              days: state.days,
              flat: !q.sort.byDate,
              statement: StatementRows(
                a.id,
                // The balance after a row only reads right in date order.
                q.sort.byDate ? statement.after : const {},
                masked: masked,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }
}

/// The month shown (#193): ‹ month › on top; this month, the balance and
/// its money in and out; an earlier month, how it closed, what it opened
/// at, and its in and out.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard(
    this.statement, {
    required this.masked,
    required this.month,
    required this.isCurrent,
    this.onPrevious,
    this.onNext,
    this.onPick,
  });

  final AccountStatement statement;
  final bool masked;
  final CycleId month;
  final bool isCurrent;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final cycle = context.watch<BudgetCycleCubit>().state;
    final range = cycle.rangeOf(month);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final bounds = statement.bounds(range);
    Widget figure(String label, Widget amount) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: context.text.bodySmall),
        amount,
      ],
    );
    return SurfaceCard(
      key: const Key('accountBalance'),
      children: [
        // Full width: the card centres what it holds.
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PeriodNavigator(
                key: const Key('accountMonth'),
                label: cycle.label(month, locale: locale),
                onPrevious: onPrevious,
                onNext: onNext,
                onLabelTap: onPick,
                previousTooltip: l.previousCycle,
                nextTooltip: l.nextCycle,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                isCurrent ? l.accountBalance : l.closingBalance,
                style: context.text.bodySmall,
              ),
              ShrinkToFit(
                alignment: AlignmentDirectional.centerStart,
                child: AmountText(
                  isCurrent ? statement.balance : bounds.closed,
                  key: const Key('accountMonthBalance'),
                  masked: masked,
                  style: context.text.headlineMedium,
                ),
              ),
              if (!isCurrent)
                Text(
                  l.openedAt(
                    masked ? '••••' : const MoneyFormat().format(bounds.opened),
                  ),
                  key: const Key('accountOpenedAt'),
                  style: context.text.bodySmall,
                ),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.l,
                runSpacing: AppSpacing.xs,
                children: [
                  figure(
                    isCurrent ? l.moneyInThisMonth : l.moneyIn,
                    AmountText(
                      statement.moneyIn(range),
                      key: const Key('accountMonthIn'),
                      masked: masked,
                      style: context.text.labelLarge?.copyWith(color: c.income),
                    ),
                  ),
                  figure(
                    l.moneyOut,
                    AmountText(
                      statement.moneyOut(range),
                      key: const Key('accountMonthOut'),
                      masked: masked,
                      style: context.text.labelLarge,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

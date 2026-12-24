import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/dates/budget_cycle.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

import '../../helpers/test_repos.dart';

void main() {
  late TestRepos r;
  late BudgetCycleCubit cycle;
  late String cash;

  setUp(() async {
    r = TestRepos();
    cycle = BudgetCycleCubit(r.settings);
    cash = await r.cashId();
  });
  tearDown(() async {
    await cycle.close();
    await r.close();
  });

  Future<void> save(
    TransactionType type,
    int rupees,
    DateTime local, {
    String? personId,
  }) => r.transactions.save(
    EntryDraft(
      type: type,
      amount: Money.major(rupees, Currency.pkr),
      accountId: cash,
      occurredAt: local.toUtc(),
      personId: personId,
    ),
  );

  Money rs(int r) => Money.major(r, Currency.pkr);

  test('a past month shows how net worth opened and closed (#186)', () async {
    await save(TransactionType.income, 10000, DateTime(2026, 9, 5, 12));
    await save(TransactionType.expense, 700, DateTime(2026, 9, 10, 12));
    final ali = await r.people.create('Ali');
    // Lent on the 20th: out of cash, owed back.
    await save(
      TransactionType.expense,
      500,
      DateTime(2026, 9, 20, 12),
      personId: ali,
    );
    await save(TransactionType.expense, 300, DateTime(2026, 10, 2, 12));
    final home = r.homeCubit(cycle)..start(now: () => DateTime(2026, 10, 6));
    await pumpEventQueue();
    expect(home.state.past, isNull);
    expect(home.state.history(cycle.state), (available: 1, back: 0));

    home.step(-1);
    await pumpEventQueue();
    final past = home.state.past!;
    expect(past.id, const CycleId(2026, 9));
    expect(past.opened.net(loans: true), {Currency.pkr: rs(0)});
    expect(past.closed.net(loans: true), {Currency.pkr: rs(9300)});
    expect(past.closed.net(loans: false), {Currency.pkr: rs(8800)});

    home.step(-1);
    await pumpEventQueue();
    expect(home.state.cycle, const CycleId(2026, 9), reason: 'no entries');

    home.showCurrent();
    await pumpEventQueue();
    expect(home.state.isCurrent, isTrue);
    expect(home.state.past, isNull);
    await home.close();
  });

  test(
    'this-cycle totals follow the month-start setting (salary on the 25th)',
    () async {
      await save(
        TransactionType.income,
        150000,
        DateTime(2026, 9, 25, 10),
      ); // salary
      await save(TransactionType.expense, 2000, DateTime(2026, 10, 3, 12));
      await save(
        TransactionType.expense,
        999,
        DateTime(2026, 9, 24, 12),
      ); // previous cycle
      await cycle.set(const BudgetCycle(25));

      final home = r.homeCubit(cycle)..start(now: () => DateTime(2026, 10, 6));
      await pumpEventQueue();

      final s = home.state;
      expect(s.cycle, const CycleId(2026, 9));
      expect(
        s.totals!.incomeIn(Currency.pkr),
        Money.major(150000, Currency.pkr),
      );
      expect(
        s.totals!.expenseIn(Currency.pkr),
        Money.major(2000, Currency.pkr),
      );
      expect(s.recent!, hasLength(3));
      expect(
        s.overview!.netWorth[Currency.pkr],
        Money.major(150000 - 2000 - 999, Currency.pkr),
      );
      await home.close();
    },
  );

  test('the budget card follows a change of home currency', () async {
    // Owner bug: set a budget in PKR, switch to USD, Home still said Rs.
    final currency = CurrencyCubit(r.settings);
    addTearDown(currency.close);
    final now = DateTime(2026, 10, 6);
    final id = cycle.state.idFor(now);
    await r.budgets.set(id, Money.major(5000, Currency.pkr));

    final home = r.homeCubit(cycle, currency)..start(now: () => now);
    addTearDown(home.close);
    await pumpEventQueue();
    expect(home.state.budgets!.currency, Currency.pkr);
    expect(home.state.budgets!.overall!.limit.currency, Currency.pkr);

    await currency.set(Currency.usd);
    await pumpEventQueue();
    expect(home.state.budgets!.currency, Currency.usd);
    expect(home.state.budgets!.overall!.limit, Money.major(5000, Currency.usd));
  });

  test('changing the month start re-buckets live', () async {
    await save(TransactionType.expense, 500, DateTime(2026, 10, 2, 12));
    final home = r.homeCubit(cycle)..start(now: () => DateTime(2026, 10, 6));
    await pumpEventQueue();
    expect(
      home.state.totals!.expenseIn(Currency.pkr),
      Money.major(500, Currency.pkr),
    );

    await cycle.set(const BudgetCycle(5)); // cycle now starts 5 Oct
    await pumpEventQueue();
    expect(home.state.cycle, const CycleId(2026, 10));
    expect(
      home.state.totals!.expenseIn(Currency.pkr),
      const Money.zero(Currency.pkr),
    );
    await home.close();
  });

  test('steps back through cycles, never past the current one', () async {
    await save(TransactionType.expense, 700, DateTime(2026, 9, 10, 12));
    await save(TransactionType.expense, 300, DateTime(2026, 10, 2, 12));
    final home = r.homeCubit(cycle)..start(now: () => DateTime(2026, 10, 6));
    await pumpEventQueue();
    expect(home.state.isCurrent, isTrue);

    home.step(1);
    await pumpEventQueue();
    expect(home.state.cycle, const CycleId(2026, 10), reason: 'no future');

    home.step(-1);
    await pumpEventQueue();
    expect(home.state.cycle, const CycleId(2026, 9));
    expect(home.state.isCurrent, isFalse);
    expect(
      home.state.totals!.expenseIn(Currency.pkr),
      Money.major(700, Currency.pkr),
    );

    // A new month-start setting snaps back to the current cycle.
    await cycle.set(const BudgetCycle.lastWorkingDay());
    await pumpEventQueue();
    expect(home.state.isCurrent, isTrue);
    await home.close();
  });
}

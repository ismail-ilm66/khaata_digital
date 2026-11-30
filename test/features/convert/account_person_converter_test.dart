import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/accounts/domain/account_type.dart';
import 'package:khaata_digital/features/convert/data/account_person_converter.dart';
import 'package:khaata_digital/features/recurring/domain/recurrence.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

import '../../helpers/test_repos.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// An account that was really a person, and back (DECISIONS #168).
void main() {
  late TestRepos r;
  late AccountPersonConverter convert;
  late int backups;
  late String cash, meezan;

  setUp(() async {
    r = TestRepos();
    backups = 0;
    convert = AccountPersonConverter.withBackup(
      r.db,
      r.accounts,
      r.people,
      r.recurring,
      () async => backups++,
    );
    cash = await r.cashId();
    meezan = await r.ledger.account('Meezan', opening: 10000000);
  });
  tearDown(() => r.close());

  Future<Map<String, int>> accountBalances() async => {
    for (final b in await r.db.accountsDao.balances())
      b.account.name: b.balanceMinor,
  };

  Future<Map<String, Money>> peopleBalances() async => {
    for (final p in (await r.people.watchOverview().first).people)
      p.person.name: p.balance[Currency.pkr] ?? rs(0),
  };

  Future<List<EntryView>> listed() async =>
      (await r.transactions.watch(const EntryQuery()).first).items;

  /// "Ali" as Hysab Kytab users keep him: an account. Balance Rs 2,300.
  Future<String> aliAccount() async {
    final ali = await r.ledger.account('Ali', opening: 100000);
    final sara = await r.people.create('Sara');
    await r.ledger.transfer(meezan, ali, 500000); // gave Ali 5,000
    await r.ledger.transfer(ali, meezan, 200000); // Ali paid back 2,000
    await r.ledger.expense(
      ali,
      100000,
      categoryId: await r.categoryId('Grocery'),
    ); // Ali paid for groceries
    await r.ledger.adjustment(ali, -30000); // a correction
    await r.ledger.expense(ali, 40000, personId: sara); // Ali paid Sara for me
    return ali;
  }

  group('account → person', () {
    test('the plan says what becomes what, and the result', () async {
      final plan = await convert.planToPerson(await aliAccount());
      expect(plan.transfers, 2);
      expect(plan.paidByThem, 2);
      expect(plan.adjustments, 1);
      expect(plan.joins, isNull);
      expect(plan.after, {Currency.pkr: rs(2300)});
      expect(plan.block, isNull);
      expect(plan.through.map((a) => a.name), containsAll(['Cash', 'Meezan']));
    });

    test('Ali joins People with the same balance; no bank moves', () async {
      final ali = await aliAccount();
      final before = await accountBalances();
      final spentBefore = await r.db.transactionsDao
          .totals(0, DateTime.utc(2100).millisecondsSinceEpoch)
          .get();

      await convert.toPerson(ali, throughId: cash);

      expect(backups, 1);
      final after = await accountBalances();
      expect(after.containsKey('Ali'), isFalse);
      expect(after['Meezan'], before['Meezan']);
      expect(after['Cash'], before['Cash'], reason: 'through, not into');
      expect(await peopleBalances(), {'Ali': rs(2300), 'Sara': rs(400)});
      // The groceries are still spending, the loans still aren't.
      expect(
        await r.db.transactionsDao
            .totals(0, DateTime.utc(2100).millisecondsSinceEpoch)
            .get(),
        spentBefore,
      );
      // "Ali paid Sara for me" is now a transfer between people.
      final pair = [
        for (final v in await listed())
          if (v.isPeopleTransfer) v,
      ];
      expect(pair.map((v) => v.peoplePair).toSet(), {
        (from: 'Ali', to: 'Sara'),
      });
      expect(
        (await r.people.watchOverview().first).people
            .singleWhere((p) => p.person.name == 'Ali')
            .person
            .opening,
        rs(1000),
      );
    });

    test('joins someone already in People with that name', () async {
      final ali = await aliAccount();
      final existing = await r.people.create('ali');
      await r.ledger.expense(cash, 50000, personId: existing);
      final plan = await convert.planToPerson(ali);
      expect(plan.joins?.id, existing);
      expect(plan.after, {Currency.pkr: rs(2800)});
      expect(await convert.toPerson(ali, throughId: cash), existing);
      expect((await peopleBalances())['ali'], rs(2800));
    });

    test('only transfers: nothing to route', () async {
      final ali = await r.ledger.account('Ali');
      await r.ledger.transfer(meezan, ali, 100000);
      final plan = await convert.planToPerson(ali);
      expect(plan.needsThrough, isFalse);
      await convert.toPerson(ali);
      expect((await peopleBalances())['Ali'], rs(1000));
    });

    test('a repeating entry using it stops it', () async {
      final ali = await aliAccount();
      await r.recurring.create(
        EntryDraft(
          type: TransactionType.transfer,
          amount: rs(100),
          accountId: meezan,
          toAccountId: ali,
          occurredAt: DateTime.utc(2026, 9),
        ),
        RecurrenceFrequency.monthly,
      );
      expect((await convert.planToPerson(ali)).block, ConvertBlock.repeating);
      expect(() => convert.toPerson(ali, throughId: cash), throwsStateError);
      expect(backups, 0);
    });
  });

  group('person → account', () {
    test('loans become transfers, write-offs adjustments', () async {
      final sami = await r.people.create('Sami', opening: rs(1000));
      await r.ledger.expense(cash, 500000, personId: sami); // gave 5,000
      await r.ledger.income(cash, 200000, personId: sami); // got 2,000 back
      await r.people.writeOff(
        sami,
        rs(500),
        occurredAt: DateTime.utc(2026, 9, 2),
      );
      final plan = await convert.planToAccount(sami);
      expect(plan.loans, 2);
      expect(plan.writeOffs, 1);
      expect(plan.after, rs(3500));
      expect(plan.block, isNull);

      final cashBefore = (await accountBalances())['Cash'];
      await convert.toAccount(sami, AccountType.wallet);
      expect(backups, 1);
      final after = await accountBalances();
      expect(after['Sami'], 350000);
      expect(after['Cash'], cashBefore);
      expect((await peopleBalances()).containsKey('Sami'), isFalse);
      expect(
        (await listed()).where((v) => v.entry.type == TransactionType.transfer),
        hasLength(2),
      );
    });

    test('a transfer between people loses its pair', () async {
      final ali = await r.people.create('Ali');
      final bilal = await r.people.create('Bilal');
      await r.transactions.saveSplit([
        (
          id: null,
          draft: EntryDraft(
            type: TransactionType.income,
            amount: rs(700),
            accountId: cash,
            personId: ali,
            occurredAt: DateTime.utc(2026, 9),
          ),
        ),
        (
          id: null,
          draft: EntryDraft(
            type: TransactionType.expense,
            amount: rs(700),
            accountId: cash,
            personId: bilal,
            occurredAt: DateTime.utc(2026, 9),
          ),
        ),
      ]);
      await convert.toAccount(ali, AccountType.wallet);
      final rows = await listed();
      expect(rows.where((v) => v.isPeopleTransfer || v.isSplitPart), isEmpty);
      expect((await peopleBalances())['Bilal'], rs(700));
      expect((await accountBalances())['Ali'], -70000);
    });

    test('a name an account already has stops it', () async {
      final meezanPerson = await r.people.create('Meezan');
      expect(
        (await convert.planToAccount(meezanPerson)).block,
        ConvertBlock.nameTaken,
      );
    });

    test('there and back again: the same balance', () async {
      final ali = await aliAccount();
      final person = await convert.toPerson(ali, throughId: cash);
      final again = await convert.toAccount(person, AccountType.bank);
      expect(
        (await r.db.accountsDao.balances())
            .singleWhere((b) => b.account.id == again)
            .balanceMinor,
        230000,
      );
    });
  });
}

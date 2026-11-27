import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/transactions/data/transactions_repository_impl.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

import '../../helpers/test_db.dart';
import '../../helpers/test_receipts.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// One entry split across categories is stored as linked parts, each
/// counted in its own category (DECISIONS #159).
void main() {
  late AppDatabase db;
  late TransactionsRepositoryImpl repo;
  late String cash;
  late Map<String, String> cat;
  final at = DateTime.utc(2026, 9, 10, 12);

  setUp(() async {
    db = testDb();
    repo = TransactionsRepositoryImpl(db, testReceiptStore());
    cash = (await db.accountsDao.balances()).single.account.id;
    cat = {for (final c in await db.categoriesDao.active()) c.name: c.id};
    // A missing name would quietly mean "no category".
    for (final name in ['Grocery', 'Home', 'Medical', 'Salary', 'Bonus']) {
      expect(cat[name], isNotNull, reason: name);
    }
  });
  tearDown(() => db.close());

  EntryDraft bill(int rupees, String category) => EntryDraft(
    type: TransactionType.expense,
    amount: rs(rupees),
    accountId: cash,
    categoryId: cat[category],
    occurredAt: at,
    note: 'Supermarket',
  );

  Future<Map<String?, int>> spending() async => {
    for (final r
        in await db.transactionsDao
            .spendingByCategory(
              DateTime.utc(2026, 9).millisecondsSinceEpoch,
              DateTime.utc(2026, 10).millisecondsSinceEpoch,
              'PKR',
            )
            .get())
      r.categoryId: r.total,
  };

  Future<List<EntryView>> listed() async =>
      (await repo.watch(const EntryQuery()).first).items;

  Future<List<String>> split(
    List<(String? id, int rupees, String cat)> lines, {
    String? group,
  }) => repo.saveSplit([
    for (final (id, rupees, c) in lines) (id: id, draft: bill(rupees, c)),
  ], group: group);

  test('each part counts in its own category; the list says 1 of 2', () async {
    await split([(null, 3000, 'Grocery'), (null, 2000, 'Home')]);
    expect(await spending(), {cat['Grocery']: 300000, cat['Home']: 200000});
    final rows = await listed();
    expect(rows, hasLength(2));
    expect(rows.map((v) => v.splitCount).toSet(), {2});
    expect(rows.map((v) => v.splitIndex).toSet(), {1, 2});
    expect(rows.first.entry.splitGroup, isNotNull);
    expect(rows.first.entry.splitGroup, rows.last.entry.splitGroup);
    // Cash went down by the whole bill.
    expect((await db.accountsDao.balances()).single.balanceMinor, -500000);
  });

  test('a split income works too', () async {
    final ids = await repo.saveSplit([
      for (final (rupees, c) in [(150000, 'Salary'), (20000, 'Bonus')])
        (
          id: null,
          draft: EntryDraft(
            type: TransactionType.income,
            amount: rs(rupees),
            accountId: cash,
            categoryId: cat[c],
            occurredAt: at,
          ),
        ),
    ]);
    expect(ids, hasLength(2));
    expect((await db.accountsDao.balances()).single.balanceMinor, 17000000);
  });

  test('deleting any part deletes the split; undo brings all back', () async {
    final ids = await split([(null, 3000, 'Grocery'), (null, 2000, 'Home')]);
    await repo.delete(ids.last);
    expect(await listed(), isEmpty);
    await repo.restore(ids.last);
    expect(await listed(), hasLength(2));
  });

  test('edit: change amounts, take a part out, back to one entry', () async {
    final ids = await split([
      (null, 3000, 'Grocery'),
      (null, 1500, 'Home'),
      (null, 500, 'Medical'),
    ]);
    final group = (await repo.byId(ids.first))!.splitGroup!;

    // Medical taken out, the rest re-shared.
    await split([
      (ids[0], 3500, 'Grocery'),
      (ids[1], 1500, 'Home'),
    ], group: group);
    expect((await repo.splitParts(group)).map((e) => e.amount), [
      rs(3500),
      rs(1500),
    ]);
    expect(await spending(), {cat['Grocery']: 350000, cat['Home']: 150000});

    // Deleting and undoing the split never revives the part taken out.
    await repo.delete(ids[0]);
    await repo.restore(ids[0]);
    expect(await listed(), hasLength(2));

    // One line left: a plain entry again.
    await split([(ids[0], 5000, 'Grocery')], group: group);
    final only = (await listed()).single;
    expect(only.entry.splitGroup, isNull);
    expect(only.isSplitPart, isFalse);
    expect(only.entry.amount, rs(5000));
  });

  test('an entry not in a split deletes alone', () async {
    final a = await repo.save(bill(100, 'Grocery'));
    await repo.save(bill(200, 'Grocery'));
    await repo.delete(a);
    expect(await listed(), hasLength(1));
    await repo.restore(a);
    expect(await listed(), hasLength(2));
  });
}

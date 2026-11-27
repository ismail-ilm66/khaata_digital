import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// Splitting one entry across categories in the editor (DECISIONS #159).
void main() {
  late AppDatabase db;

  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() async => db = await setUpTestApp());

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  Future<List<EntryView>> entries(WidgetTester t) async => (await t.runAsync(
    () => getIt<TransactionsRepository>().watch(const EntryQuery()).first,
  ))!.items;

  Future<void> pickCategory(WidgetTester t, int line, String name) async {
    await t.tap(find.byKey(Key('categoryLinePick-$line')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('sheetSearch')), name);
    await t.pumpAndSettle();
    await t.tap(find.text(name).last);
    await t.pumpAndSettle();
  }

  /// The database answers in real time; screens settle in fake time.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpAndSettle();
  }

  Future<void> save(WidgetTester t) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saveEntry')));
    await settle(t);
  }

  testWidgets('split a bill in two, edit it, then make it one again', (
    t,
  ) async {
    await start(t);
    await t.tap(find.bySemanticsLabel('Add'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('amountField')), '5000');
    await t.tap(find.byKey(const Key('account-Cash')));
    await t.tap(find.byKey(const Key('category-Grocery')));
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();

    await revealAndTap(t, find.byKey(const Key('splitCategories')));
    // Bill split with people and Repeat step aside.
    expect(find.byKey(const Key('splitChip')), findsNothing);
    expect(find.byKey(const Key('repeatChip')), findsNothing);
    // The second line has no category yet: it says so, not "Rs 0 over".
    expect(find.text('Grocery'), findsWidgets);
    expect(
      find.text('Each line needs a category and an amount'),
      findsOneWidget,
    );

    await pickCategory(t, 1, 'Home');
    await t.enterText(find.byKey(const Key('categoryLineAmount-1')), '2000');
    await t.pumpAndSettle();
    // The first line takes what's left.
    expect(find.text('Adds up to Rs 5,000'), findsOneWidget);
    await save(t);

    var rows = await entries(t);
    expect(rows, hasLength(2));
    expect(
      {for (final v in rows) v.category!.name: v.entry.amount},
      {'Grocery': rs(3000), 'Home': rs(2000)},
    );

    // Editing either part opens the whole split.
    final group = rows.first.entry.splitGroup!;
    await t.runAsync(() async {});
    await t.tap(find.text('Home').first);
    await settle(t);
    await t.tap(find.byKey(const Key('editEntry')));
    await settle(t);
    expect(find.byKey(const Key('categoryLine-0')), findsOneWidget);
    expect(find.byKey(const Key('categoryLine-1')), findsOneWidget);

    // Too much on one line: no saving until it adds up.
    await t.enterText(find.byKey(const Key('categoryLineAmount-0')), '4000');
    await t.pumpAndSettle();
    expect(find.text('Rs 1,000 more than the total'), findsOneWidget);

    // Take Home out: one line left, a plain Grocery entry of Rs 5,000.
    await t.tap(find.byKey(const Key('categoryLineRemove-1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('categoryLine-0')), findsNothing);
    await save(t);

    rows = await entries(t);
    expect(rows, hasLength(1));
    expect(rows.single.entry.amount, rs(5000));
    expect(rows.single.entry.splitGroup, isNull);
    expect(rows.single.category!.name, 'Grocery');
    expect(
      await t.runAsync(() => getIt<TransactionsRepository>().splitParts(group)),
      isEmpty,
    );
    expect(db, isNotNull);
  });

  testWidgets('deleting a part deletes the split; undo brings both back', (
    t,
  ) async {
    await t.runAsync(() async {
      final cash = (await db.accountsDao.balances()).single.account.id;
      final cat = {
        for (final c in await db.categoriesDao.active()) c.name: c.id,
      };
      EntryDraft part(int rupees, String c) => EntryDraft(
        type: TransactionType.expense,
        amount: rs(rupees),
        accountId: cash,
        categoryId: cat[c],
        occurredAt: DateTime.now().toUtc(),
        note: 'Supermarket',
      );
      await getIt<TransactionsRepository>().saveSplit([
        (id: null, draft: part(3000, 'Grocery')),
        (id: null, draft: part(2000, 'Home')),
      ]);
    });
    await start(t);
    await reveal(t, find.text('Supermarket').first);
    expect(find.byKey(const Key('splitPartMark')), findsNWidgets(2));
    await t.tap(find.text('Supermarket').first);
    await t.pumpAndSettle();
    expect(find.text('Split across 2 categories'), findsOneWidget);

    await t.tap(find.byKey(const Key('deleteEntry')));
    await t.pumpAndSettle();
    expect(find.text('Delete the whole split?'), findsOneWidget);
    await t.tap(find.byKey(const Key('confirmAction')));
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(await entries(t), isEmpty);

    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(await entries(t), hasLength(2));
  });
}

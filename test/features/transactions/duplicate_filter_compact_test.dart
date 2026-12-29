import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/widgets/amount_text.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/categories/presentation/category_badge.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// Totals for a filter (#214), Duplicate (#215) and Compact lists (#216).
void main() {
  late AppDatabase db;
  late String cash;
  late Map<String, String> cat;

  setUp(() async {
    db = await setUpTestApp();
    cash = (await db.accountsDao.balances()).single.account.id;
    cat = {for (final c in await db.categoriesDao.active()) c.name: c.id};
  });

  TransactionsRepository repo() => getIt<TransactionsRepository>();

  /// Earlier today, so it's in this month whatever the date.
  DateTime earlier(int minutes) =>
      DateTime.now().toUtc().subtract(Duration(minutes: minutes));

  Future<String> spend(
    WidgetTester t,
    int rupees,
    String note, {
    List<String> tags = const [],
    String category = 'Grocery',
    TransactionType type = TransactionType.expense,
    int minutes = 30,
  }) async => (await t.runAsync(
    () => repo().save(
      EntryDraft(
        type: type,
        amount: Money.major(rupees, Currency.pkr),
        accountId: cash,
        categoryId: type == TransactionType.expense ? cat[category] : null,
        occurredAt: earlier(minutes),
        note: note,
        tags: tags,
      ),
    ),
  ))!;

  Future<List<EntryView>> entries(WidgetTester t) async =>
      (await t.runAsync(() => repo().watch(const EntryQuery()).first))!.items;

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text('Transactions'),
      ),
    );
    await t.pumpAndSettle();
  }

  group('A filter adds up', () {
    test('every match counts, udhaar counted but not added', () async {
      final ali = await db.peopleDao.create(name: 'Ali');
      Future<void> add(int rs, TransactionType type, {String? person}) =>
          repo().save(
            EntryDraft(
              type: type,
              amount: Money.major(rs, Currency.pkr),
              accountId: cash,
              personId: person,
              occurredAt: DateTime.now().toUtc(),
              tags: const ['Office'],
            ),
          );
      await add(500, TransactionType.expense);
      await add(300, TransactionType.expense);
      await add(1000, TransactionType.income);
      await add(700, TransactionType.expense, person: ali);
      // Not tagged: left out.
      await repo().save(
        EntryDraft(
          type: TransactionType.expense,
          amount: Money.major(9999, Currency.pkr),
          accountId: cash,
          occurredAt: DateTime.now().toUtc(),
        ),
      );
      final s = await repo()
          .watchSummary(const EntryQuery(tags: {'Office'}, limit: 1))
          .first;
      expect(s.count, 4);
      expect(s.totals.expenseIn(Currency.pkr).minor, 80000);
      expect(s.totals.incomeIn(Currency.pkr).minor, 100000);
    });

    testWidgets('Transactions shows the tag\'s total under the month', (
      t,
    ) async {
      await spend(t, 2300, 'Fruit', tags: ['Office']);
      await spend(t, 780, 'Chai', tags: ['Office'], category: 'Food & Drink');
      await spend(t, 5000, 'Shoes', category: 'Shopping');
      await start(t);
      expect(find.byKey(const Key('filteredTotal')), findsNothing);

      await t.tap(find.byKey(const Key('moreFilters')));
      await t.pumpAndSettle();
      await t.tap(find.text('Tag').last);
      await t.pumpAndSettle();
      await t.tap(find.text('Office').last);
      await t.pumpAndSettle();
      await t.tap(find.text('Done').last);
      await t.pumpAndSettle();
      await waitFor(t, find.byKey(const Key('filteredSpent')));

      expect(find.text('2 entries'), findsOneWidget);
      expect(
        t.widget<AmountText>(find.byKey(const Key('filteredSpent'))).money,
        Money.major(-3080, Currency.pkr),
      );
      // The month card still has everything.
      expect(
        t.widget<AmountText>(find.byKey(const Key('monthSpent'))).money.minor,
        808000,
      );
    });
  });

  group('Duplicate', () {
    testWidgets('from an entry\'s page: Add opens filled in, dated today', (
      t,
    ) async {
      final old = DateTime.now().toUtc().subtract(const Duration(days: 3));
      await t.runAsync(
        () => repo().save(
          EntryDraft(
            type: TransactionType.expense,
            amount: Money.major(450, Currency.pkr),
            accountId: cash,
            categoryId: cat['Food & Drink'],
            occurredAt: old,
            note: 'Lunch',
            tags: const ['Office'],
          ),
        ),
      );
      await start(t);
      await revealAndTap(t, find.text('Lunch'));
      await t.tap(find.byKey(const Key('duplicateEntry')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('copyNote')), findsOneWidget);
      await revealAndTap(t, find.text('Save expense'));

      final all = await entries(t);
      expect(all, hasLength(2));
      final copy = all.firstWhere((v) => v.entry.occurredAt.isAfter(old));
      expect(copy.entry.note, 'Lunch');
      expect(copy.entry.amount, Money.major(450, Currency.pkr));
      expect(copy.entry.categoryId, cat['Food & Drink']);
      expect(copy.entry.tags, ['Office']);
      expect(
        DateUtils.isSameDay(copy.entry.occurredAt.toLocal(), DateTime.now()),
        isTrue,
      );
    });

    testWidgets('long-press: Add again today, and Undo takes it back', (
      t,
    ) async {
      await spend(t, 450, 'Lunch', category: 'Food & Drink', minutes: 120);
      await start(t);
      await t.longPress(find.text('Lunch'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add again today'));
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      // The toast, and the success buzz once the copy is saved.
      await t.pump(const Duration(milliseconds: 200));
      expect(await entries(t), hasLength(2));
      expect(find.text('Added again for today'), findsOneWidget);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      expect(await entries(t), hasLength(1));
      // The success buzz's second tick.
      await t.pump(const Duration(milliseconds: 200));
    });

    test('a split is copied whole, into a split of its own', () async {
      EntryDraft part(int rs, String c) => EntryDraft(
        type: TransactionType.expense,
        amount: Money.major(rs, Currency.pkr),
        accountId: cash,
        categoryId: cat[c],
        occurredAt: DateTime.utc(2026, 9, 1, 12),
        note: 'Supermarket',
      );
      final ids = await repo().saveSplit([
        (id: null, draft: part(3000, 'Grocery')),
        (id: null, draft: part(2000, 'Home')),
      ]);
      // Stored to the millisecond.
      final at = DateTime.fromMillisecondsSinceEpoch(
        DateTime.now().millisecondsSinceEpoch,
        isUtc: true,
      );
      final copy = (await repo().duplicate(ids.last, at))!;
      final group = (await repo().byId(copy))!.splitGroup;
      expect(group, isNotNull);
      expect(group, isNot((await repo().byId(ids.first))!.splitGroup));
      final parts = await repo().splitParts(group!);
      expect([for (final p in parts) p.amount.minor]..sort(), [200000, 300000]);
      expect(parts.every((p) => p.occurredAt == at), isTrue);
    });
  });

  testWidgets('Compact lists: smaller rows once switched on', (t) async {
    await spend(t, 450, 'Lunch', category: 'Food & Drink');
    await start(t);
    double badge() => t.widget<CategoryBadge>(find.byType(CategoryBadge)).size;
    expect(badge(), 40);
    await t.runAsync(() => getIt<CompactListsCubit>().set(true));
    await t.pumpAndSettle();
    expect(badge(), 32);
  });
}

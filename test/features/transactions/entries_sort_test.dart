import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';
import 'package:khaata_digital/features/transactions/presentation/entries_screen.dart';
import 'package:khaata_digital/features/transactions/presentation/widgets/entry_tile.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// "Which amount is biggest in this category?" (Play review; DECISIONS
/// #158): a category's entries sort by amount.
void main() {
  late AppDatabase db;

  setUp(() async => db = await setUpTestApp());

  testWidgets('a category\'s entries, largest first', (t) async {
    late String grocery;
    await t.runAsync(() async {
      final cash = (await db.accountsDao.balances()).single.account.id;
      grocery = (await db.categoriesDao.active())
          .firstWhere((c) => c.name == 'Grocery')
          .id;
      final now = DateTime.now().toUtc();
      for (final (rupees, note, hours) in [
        (800, 'Milk', 1),
        (6400, 'Monthly ration', 2),
        (2300, 'Fruit', 3),
      ]) {
        await getIt<TransactionsRepository>().save(
          EntryDraft(
            type: TransactionType.expense,
            amount: Money.major(rupees, Currency.pkr),
            accountId: cash,
            categoryId: grocery,
            occurredAt: now.subtract(Duration(hours: hours)),
            note: note,
          ),
        );
      }
    });
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(
      t
          .element(find.byType(GlassNavBar))
          .push(
            Routes.entries,
            extra: EntriesArgs(
              title: 'Grocery',
              query: EntryQuery(categoryIds: {grocery}),
            ),
          ),
    );
    await t.pumpAndSettle();
    await waitFor(t, find.byType(EntryTile));

    List<String> notes() => [
      for (final tile in t.widgetList<EntryTile>(find.byType(EntryTile)))
        tile.view.entry.note,
    ];
    expect(notes(), ['Milk', 'Monthly ration', 'Fruit'], reason: 'newest');

    await t.tap(find.byKey(const Key('sortEntries')));
    await t.pumpAndSettle();
    await t.tap(find.text('Largest first'));
    await t.pumpAndSettle();
    expect(notes(), ['Monthly ration', 'Fruit', 'Milk']);
  });
}

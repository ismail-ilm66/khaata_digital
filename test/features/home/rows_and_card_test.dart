import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/budget_cycle.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/core/widgets/hero_card.dart';
import 'package:khaata_digital/features/budgets/presentation/budget_bar.dart';
import 'package:khaata_digital/features/home/domain/home_card_style.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';
import 'package:khaata_digital/features/transactions/presentation/widgets/entry_tile.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// Entry rows in three lines, and the Home card's colour (#226).
void main() {
  late AppDatabase db;
  late String cash;
  late Map<String, String> cat;

  setUp(() async {
    db = await setUpTestApp();
    cash = (await db.accountsDao.balances()).single.account.id;
    cat = {for (final c in await db.categoriesDao.active()) c.name: c.id};
  });

  Future<void> spend(
    WidgetTester t,
    int rupees,
    String category, {
    String note = '',
    int minutes = 30,
  }) => t.runAsync(
    () => getIt<TransactionsRepository>().save(
      EntryDraft(
        type: TransactionType.expense,
        amount: Money.major(rupees, Currency.pkr),
        accountId: cash,
        categoryId: cat[category],
        occurredAt: DateTime.now().toUtc().subtract(Duration(minutes: minutes)),
        note: note,
      ),
    ),
  );

  Future<void> start(WidgetTester t, {String? tab}) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    if (tab != null) {
      await t.tap(
        find.descendant(of: find.byType(GlassNavBar), matching: find.text(tab)),
      );
      await t.pumpAndSettle();
    }
  }

  Finder inRow(String text) =>
      find.descendant(of: find.byType(EntryTile), matching: find.text(text));

  testWidgets('a note gets its own line under the category and account', (
    t,
  ) async {
    const note = 'Zauq biryani per head with the team';
    await spend(t, 760, 'Food & Drink', note: note);
    await spend(t, 2299, 'Grocery', minutes: 60);
    await start(t, tab: 'Transactions');

    expect(inRow('Food & Drink'), findsOneWidget);
    expect(inRow(note), findsOneWidget);
    expect(t.widget<Text>(find.byKey(const Key('entryNote'))).data, note);
    expect(inRow('Cash'), findsNWidgets(2));
    // No note: two lines, as before.
    expect(inRow('Grocery'), findsOneWidget);
    expect(find.byKey(const Key('entryNote')), findsOneWidget);

    // Compact lists keep two lines: the note leads.
    await t.runAsync(() => getIt<CompactListsCubit>().set(true));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('entryNote')), findsNothing);
    expect(inRow(note), findsOneWidget);
    expect(inRow('Food & Drink · Cash'), findsOneWidget);
  });

  testWidgets('Settings → Home card: the deep green, with a bar for the '
      'budget instead of the ring', (t) async {
    await spend(t, 760, 'Food & Drink');
    await t.runAsync(
      () => db.budgetsDao.setBudget(
        const BudgetCycle.calendar().idFor(DateTime.now()),
        8000000,
      ),
    );
    await start(t);
    HeroCard card() => t.widget<HeroCard>(find.byType(HeroCard));
    expect(card().deep, isFalse);
    expect(find.byType(BudgetRing), findsOneWidget);
    expect(find.byType(BudgetBar), findsNothing);

    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.settings));
    await t.pumpAndSettle();
    await reveal(t, find.text('Deep green'));
    await t.tap(find.text('Deep green'));
    await t.pumpAndSettle();
    expect(
      await t.runAsync(
        () => getIt<SettingsRepository>().read(SettingKey.homeCardStyle),
      ),
      'deep',
    );
    t.element(find.byKey(const Key('homeCardSelector'))).pop();
    await t.pumpAndSettle();

    expect(card().deep, isTrue);
    expect(find.byType(BudgetRing), findsNothing);
    expect(find.byType(BudgetBar), findsOneWidget);
    // In and Out are still there, and still open their entries.
    expect(find.byKey(const Key('statIncome')), findsOneWidget);
    expect(find.byKey(const Key('statSpent')), findsOneWidget);
    expect(getIt<HomeCardStyleCubit>().state, HomeCardStyle.deep);
  });
}

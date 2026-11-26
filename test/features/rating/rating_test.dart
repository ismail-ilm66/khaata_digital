import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/rating/data/rating_prompt.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/ui.dart';

/// Asking for a rating without nagging (DECISIONS #155).
void main() {
  late AppDatabase db;
  late RatingPrompt prompt;

  setUp(() async {
    db = await setUpTestApp();
    prompt = getIt<RatingPrompt>();
  });

  /// [n] entries, made [daysAgo] days ago.
  Future<void> entries(int n, {int daysAgo = 4}) async {
    final ledger = TestLedger(db);
    final cash = (await db.accountsDao.balances()).single.account.id;
    for (var i = 0; i < n; i++) {
      await ledger.expense(cash, 1000);
    }
    await db.customStatement(
      'UPDATE transactions SET created_at = created_at - ?',
      [Duration(days: daysAgo).inMilliseconds],
    );
  }

  Future<String> stored() => db.settingsDao.read(SettingKey.ratingNextAsk);

  group('when it may ask', () {
    test('not before 10 entries', () async {
      await entries(RatingPrompt.minEntries - 1);
      expect(await prompt.due(), isFalse);
      await entries(1);
      expect(await prompt.due(), isTrue);
    });

    test('not in the first 3 days of use', () async {
      await entries(RatingPrompt.minEntries, daysAgo: 1);
      expect(await prompt.due(), isFalse);
      expect(
        await prompt.due(now: DateTime.now().add(const Duration(days: 3))),
        isTrue,
      );
    });

    test('"Not now" waits a week; "Rate it" never asks again', () async {
      await entries(RatingPrompt.minEntries);
      final now = DateTime.now();
      await prompt.later(now: now);
      expect(await prompt.due(now: now.add(const Duration(days: 6))), false);
      expect(await prompt.due(now: now.add(const Duration(days: 7))), true);

      await prompt.rated();
      expect(await stored(), RatingPrompt.never);
      expect(await prompt.due(now: now.add(const Duration(days: 999))), false);
    });
  });

  group('in the app', () {
    Future<void> start(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
    }

    /// Lets the database answer (real time) and the pause before the
    /// sheet pass (fake time).
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 20; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();
    }

    Future<void> saveExpense(WidgetTester t) async {
      await t.tap(find.bySemanticsLabel('Add'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('amountField')), '700');
      await t.tap(find.byKey(const Key('account-Cash')));
      await t.tap(find.byKey(const Key('category-Food & Drink')));
      await t.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('saveEntry')));
      await settle(t);
    }

    testWidgets('after a save, once it has earned it; Not now snoozes', (
      t,
    ) async {
      await t.runAsync(() => entries(RatingPrompt.minEntries));
      await start(t);
      await saveExpense(t);
      expect(find.byKey(const Key('ratingSheet')), findsOneWidget);
      expect(find.text('Rate Kharcha on Google Play?'), findsOneWidget);

      await t.tap(find.byKey(const Key('ratingLater')));
      await settle(t);
      final next = int.parse((await t.runAsync(stored))!);
      expect(
        next,
        greaterThan(
          DateTime.now().add(const Duration(days: 6)).millisecondsSinceEpoch,
        ),
      );

      // The next save, the same week, doesn't ask.
      await saveExpense(t);
      expect(find.byKey(const Key('ratingSheet')), findsNothing);
    });

    testWidgets('Rate it opens Google Play and never asks again', (t) async {
      await t.runAsync(() => entries(RatingPrompt.minEntries));
      await start(t);
      await saveExpense(t);
      expect(find.byKey(const Key('ratingSheet')), findsOneWidget);
      await t.tap(find.byKey(const Key('ratingRate')));
      await settle(t);
      expect((getIt<AppStore>() as FakeAppStore).opened, 1);
      expect(await t.runAsync(stored), RatingPrompt.never);
    });

    testWidgets('a new user is never asked', (t) async {
      await start(t);
      await saveExpense(t);
      expect(find.byKey(const Key('ratingSheet')), findsNothing);
    });

    testWidgets('More has Share and Rate', (t) async {
      await start(t);
      await t.tap(
        find.descendant(
          of: find.byType(GlassNavBar),
          matching: find.text('More'),
        ),
      );
      await t.pumpAndSettle();
      await reveal(t, find.byKey(const Key('shareTile')));
      await revealAndTap(t, find.byKey(const Key('rateTile')));
      expect((getIt<AppStore>() as FakeAppStore).opened, 1);
    });
  });
}

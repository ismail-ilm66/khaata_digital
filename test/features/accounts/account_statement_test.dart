import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/date_range.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/amount_text.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/accounts/data/accounts_repository_impl.dart';
import 'package:khaata_digital/features/accounts/domain/account.dart';
import 'package:khaata_digital/features/accounts/presentation/account_form_screen.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

/// Tapping an account opens its statement (DECISIONS #166).
void main() {
  Money pkr(int rupees) => Money.major(rupees, Currency.pkr);
  DateTime aug(int day) => DateTime.utc(2026, 8, day, 12);

  group('the statement', () {
    late AppDatabase db;
    late TestLedger ledger;

    setUp(() {
      db = testDb();
      ledger = TestLedger(db);
    });
    tearDown(() => db.close());

    Future<AccountStatement> statementOf(String id) async =>
        (await AccountsRepositoryImpl(db).watchStatement(id).first)!;

    test('the balance after each entry, from the opening balance', () async {
      final a = await ledger.account('Meezan', opening: 1000000);
      final b = await ledger.account('HBL');
      final usd = await ledger.account('Payoneer', currency: 'USD');
      final salary = await ledger.income(a, 500000, at: aug(1));
      final rent = await ledger.expense(a, 200000, at: aug(2));
      // Out to HBL, and in from dollars (credited in rupees).
      final out = await ledger.transfer(a, b, 300000);
      await ledger.transfer(usd, a, 1000, currency: 'USD', toAmount: 280000);
      // A deleted entry counts for nothing.
      final gone = await ledger.expense(a, 99900, at: aug(3));
      await db.customUpdate(
        'UPDATE transactions SET deleted_at = 1 WHERE id = ?',
        variables: [Variable.withString(gone)],
      );

      final s = await statementOf(a);
      expect(s.after[salary], pkr(15000));
      expect(s.after[rent], pkr(13000));
      expect(s.after.containsKey(gone), isFalse);
      expect(s.after, hasLength(4));
      expect(s.balance, pkr(12800)); // 13,000 − 3,000 + 2,800
      expect(
        (await db.accountsDao.balances())
            .singleWhere((r) => r.account.id == a)
            .balanceMinor,
        s.balance.minor,
        reason: 'the same balance the Accounts screen shows',
      );
      expect(s.after[out], isNotNull);

      final august = DateRange(DateTime.utc(2026, 8), DateTime.utc(2026, 9));
      expect(s.moneyIn(august), pkr(5000));
      expect(s.moneyOut(august), pkr(2000));
    });

    test('no entries: the opening balance', () async {
      final a = await ledger.account('Cash box', opening: 50000);
      final s = await statementOf(a);
      expect(s.balance, pkr(500));
      expect(s.after, isEmpty);
    });

    test('an adjustment moves it either way', () async {
      final a = await ledger.account('Wallet', opening: 100000);
      await ledger.adjustment(a, -30000);
      expect((await statementOf(a)).balance, pkr(700));
    });
  });

  group('in the app', () {
    late AppDatabase db;
    late String cash;

    setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
    tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

    setUp(() async {
      db = await setUpTestApp();
      cash = (await db.accountsDao.balances()).single.account.id;
    });

    Future<void> openCash(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.accounts));
      await t.pumpAndSettle();
      await t.tap(find.text('Cash').last);
      await t.pumpAndSettle();
    }

    testWidgets('Accounts → an account: balance, and the balance after each '
        'row', (t) async {
      final ledger = TestLedger(db);
      final lunch = (await t.runAsync(
        () => ledger.expense(cash, 50000, at: DateTime.now().toUtc()),
      ))!;
      final pay = (await t.runAsync(
        () => ledger.income(
          cash,
          200000,
          at: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        ),
      ))!;
      await openCash(t);

      expect(find.byKey(const Key('accountBalance')), findsOneWidget);
      expect(find.byKey(Key('balanceAfter-$pay')), findsOneWidget);
      expect(find.byKey(Key('balanceAfter-$lunch')), findsOneWidget);

      // Only expenses: still by date, so the balances still show.
      await t.tap(find.byKey(const Key('kind-expenses')));
      await t.pumpAndSettle();
      expect(find.byKey(Key('balanceAfter-$lunch')), findsOneWidget);
      expect(find.byKey(Key('balanceAfter-$pay')), findsNothing);
    });

    testWidgets('the eye hides and shows the balances', (t) async {
      final ledger = TestLedger(db);
      final lunch = (await t.runAsync(
        () => ledger.expense(cash, 50000, at: DateTime.now().toUtc()),
      ))!;
      await openCash(t);
      String after() => t
          .widget<AmountText>(find.byKey(Key('balanceAfter-$lunch')))
          .masked
          .toString();
      expect(after(), 'false');
      await t.tap(find.byKey(const Key('accountEye')));
      await t.pumpAndSettle();
      expect(after(), 'true');
      await t.tap(find.byKey(const Key('accountEye')));
      await t.pumpAndSettle();
      expect(after(), 'false');
    });

    testWidgets('sorted by amount: no balance after a row', (t) async {
      final ledger = TestLedger(db);
      final lunch = (await t.runAsync(
        () => ledger.expense(cash, 50000, at: DateTime.now().toUtc()),
      ))!;
      await openCash(t);
      await t.tap(find.text('Newest'));
      await t.pumpAndSettle();
      await t.tap(find.text('Largest first').last);
      await t.pumpAndSettle();
      expect(find.byKey(Key('balanceAfter-$lunch')), findsNothing);
    });

    testWidgets('the pencil edits; archiving goes back to the list', (t) async {
      await openCash(t);
      await t.tap(find.byKey(const Key('editAccount')));
      await t.pumpAndSettle();
      expect(find.byType(AccountFormScreen), findsOneWidget);
      await t.tap(find.byKey(const Key('archiveAccount')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('accountBalance')), findsNothing);
      expect(find.byKey(const Key('archivedSection')), findsOneWidget);
      expect(
        GoRouter.of(
          t.element(find.byKey(const Key('archivedSection'))),
        ).routerDelegate.currentConfiguration.last.matchedLocation,
        Routes.accounts,
      );
    });
  });
}

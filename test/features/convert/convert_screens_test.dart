import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/accounts/presentation/account_screen.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/people/presentation/person_screen.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

/// The review pages for moving an account to People and back
/// (DECISIONS #168).
void main() {
  late AppDatabase db;
  late String cash;

  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() async {
    db = await setUpTestApp();
    cash = (await db.accountsDao.balances()).single.account.id;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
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
  }

  /// Until [f] shows: the backup taken first needs real time.
  Future<void> settleUntil(WidgetTester t, Finder f) async {
    for (var i = 0; i < 100 && f.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  /// Text as shown, with amounts' no-break spaces as plain ones.
  Finder shown(String text) => find.byWidgetPredicate(
    (w) => w is Text && w.data?.replaceAll('\u00a0', ' ') == text,
  );

  testWidgets(
    'account → person: review, pick the account, move',
    (t) async {
      final ali = (await t.runAsync(() async {
        final l = TestLedger(db);
        final ali = await l.account('Ali');
        await l.transfer(cash, ali, 50000);
        await l.expense(ali, 10000);
        return ali;
      }))!;
      await start(t);
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.toPerson(ali)));
      await settle(t);

      expect(find.text('Move Ali to People'), findsWidgets);
      expect(find.text('1 transfer'), findsOneWidget);
      expect(find.text('1 paid by Ali'), findsOneWidget);
      expect(shown('Ali owes you Rs 400'), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('convertGo')));
      await t.tap(find.byKey(const Key('convertGo')));
      await settleUntil(t, find.byType(PersonScreen));

      expect(find.byType(PersonScreen), findsOneWidget);
      final people = (await t.runAsync(
        () => getIt<PeopleRepository>().watchOverview().first,
      ))!.people;
      expect(people.single.person.name, 'Ali');
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  testWidgets(
    'person → account from the ⋯ menu',
    (t) async {
      final sami = (await t.runAsync(() async {
        final id = await getIt<PeopleRepository>().create('Sami');
        await TestLedger(db).expense(cash, 30000, personId: id);
        return id;
      }))!;
      await start(t);
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.person(sami)));
      await settle(t);
      await t.tap(find.byTooltip('Show menu'));
      await settle(t);
      await t.tap(find.byKey(const Key('toAccountItem')));
      await settle(t);

      expect(find.text('1 loan'), findsOneWidget);
      await t.tap(find.byKey(const Key('type-bank')));
      await t.pump();
      await t.ensureVisible(find.byKey(const Key('convertGo')));
      await t.tap(find.byKey(const Key('convertGo')));
      await settleUntil(t, find.byType(AccountScreen));

      expect(find.byType(AccountScreen), findsOneWidget);
      final rows = (await t.runAsync(db.accountsDao.balances))!;
      expect(
        rows.singleWhere((r) => r.account.name == 'Sami').balanceMinor,
        30000,
      );
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/people/data/people_repository_impl.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_repos.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// What was owed before the app: a person's starting balance moves no
/// account and is the first line of their history (DECISIONS #150).
void main() {
  group('repository', () {
    late TestRepos r;
    late PeopleRepositoryImpl repo;
    late String cash;

    setUp(() async {
      r = TestRepos();
      repo = PeopleRepositoryImpl(r.db, r.transactions);
      cash = await r.cashId();
    });
    tearDown(() => r.close());

    test('counts in the balance and starts the ledger', () async {
      final ali = await repo.create('Ali', opening: rs(5000));
      final sara = await repo.create('Sara', opening: -rs(1200));
      await r.ledger.income(cash, 200000, personId: ali);

      final o = await repo.watchOverview().first;
      expect(o.receivable, {Currency.pkr: rs(3000)});
      expect(o.payable, {Currency.pkr: rs(1200)});

      final ledger = await repo.watchLedger(ali).first;
      expect(ledger, hasLength(2));
      expect(ledger.last.opening, rs(5000));
      expect(ledger.last.runningBalance, rs(5000));
      expect(ledger.first.runningBalance, rs(3000));
      expect((await repo.watchLedger(sara).first).single.delta, -rs(1200));

      // No account moved.
      expect(await r.ledger.balanceOf(cash), 200000);
    });

    test(
      'a zero starting balance is none; it can be set and removed',
      () async {
        final ali = await repo.create('Ali', opening: rs(0));
        expect(await repo.watchLedger(ali).first, isEmpty);

        await repo.setOpening(ali, -rs(700));
        expect((await repo.watchPerson(ali).first)!.opening, -rs(700));
        expect((await repo.watchOverview().first).payable, {
          Currency.pkr: rs(700),
        });

        await repo.setOpening(ali, null);
        expect((await repo.watchPerson(ali).first)!.opening, isNull);
        expect(
          (await repo.watchOverview().first).people.single.isSettled,
          true,
        );
      },
    );

    test('stays the oldest line, even before back-dated entries', () async {
      final ali = await repo.create('Ali', opening: rs(1000));
      await r.ledger.expense(
        cash,
        50000,
        personId: ali,
        at: DateTime.utc(2000, 1, 1),
      );
      final ledger = await repo.watchLedger(ali).first;
      expect(ledger.last.opening, rs(1000));
      expect(ledger.first.runningBalance, rs(1500));
    });
  });

  group('screens', () {
    late AppDatabase db;

    setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
    tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

    setUp(() async {
      db = await setUpTestApp();
    });

    Future<void> start(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.people));
      await t.pumpAndSettle();
    }

    Future<Map<Currency, Money>> balanceOf(WidgetTester t, String name) async =>
        (await t.runAsync(
          () => getIt<PeopleRepository>().watchOverview().first,
        ))!.people.singleWhere((p) => p.person.name == name).balance;

    testWidgets('add a person who already owes me', (t) async {
      await start(t);
      await t.tap(find.byKey(const Key('addPerson')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('personNameField')), 'Ahmed');
      await t.enterText(find.byKey(const Key('openingAmount')), '5000');
      await t.tap(find.byKey(const Key('personSave')));
      await t.pumpAndSettle();

      expect(find.text('Ahmed'), findsWidgets);
      expect(find.byKey(const Key('openingLine')), findsOneWidget);
      expect(find.text('Starting balance'), findsOneWidget);
      // Before everything, so no day of its own (#227).
      expect(
        find.descendant(
          of: find.byKey(const Key('openingLine')),
          matching: find.text('Owed you'),
        ),
        findsOneWidget,
      );
      expect(await balanceOf(t, 'Ahmed'), {Currency.pkr: rs(5000)});
      final cash = (await t.runAsync(() => db.accountsDao.balances()))!;
      expect(cash.single.balanceMinor, 0, reason: 'no account moved');
    });

    testWidgets('add a person I owe; no amount means none', (t) async {
      await start(t);
      await t.tap(find.byKey(const Key('addPerson')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('personNameField')), 'Bilal');
      await t.enterText(find.byKey(const Key('openingAmount')), '300');
      await t.tap(find.text('I owe them'));
      await t.tap(find.byKey(const Key('personSave')));
      await t.pumpAndSettle();
      expect(await balanceOf(t, 'Bilal'), {Currency.pkr: -rs(300)});

      await t.pageBack();
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('addPerson')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('personNameField')), 'Omar');
      await t.pump();
      await t.tap(find.byKey(const Key('personSave')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('openingLine')), findsNothing);
      expect(await balanceOf(t, 'Omar'), isEmpty);
    });

    testWidgets('edit it, delete it, undo', (t) async {
      final ali = (await t.runAsync(
        () => getIt<PeopleRepository>().create('Ali', opening: rs(5000)),
      ))!;
      await start(t);
      unawaited(
        t.element(find.byType(Navigator).last).push(Routes.person(ali)),
      );
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('openingLine')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('openingAmount')), '4000');
      await t.tap(find.byKey(const Key('openingSave')));
      await t.pumpAndSettle();
      expect(await balanceOf(t, 'Ali'), {Currency.pkr: rs(4000)});

      await t.tap(find.byKey(const Key('openingLine')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('openingDelete')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('openingLine')), findsNothing);
      expect(await balanceOf(t, 'Ali'), isEmpty);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(await balanceOf(t, 'Ali'), {Currency.pkr: rs(4000)});
    });

    testWidgets('a person added earlier gets one from the menu', (t) async {
      final ali = (await t.runAsync(
        () => getIt<PeopleRepository>().create('Ali'),
      ))!;
      await start(t);
      unawaited(
        t.element(find.byType(Navigator).last).push(Routes.person(ali)),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const Key('openingDelete')), findsNothing);

      await t.tap(find.byType(PopupMenuButton<void>));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('startingBalanceItem')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('openingDelete')), findsNothing);
      await t.enterText(find.byKey(const Key('openingAmount')), '250');
      await t.tap(find.text('I owe them'));
      await t.tap(find.byKey(const Key('openingSave')));
      await t.pumpAndSettle();
      expect(await balanceOf(t, 'Ali'), {Currency.pkr: -rs(250)});
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/people/presentation/people_screen.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/features/categories/domain/category_kind.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/features/home/domain/home_layout.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/ui.dart';

/// Arrange Home (DECISIONS #204): sections moved, hidden and added right
/// on Home, the quick actions chosen, all remembered.
void main() {
  group('HomeLayout', () {
    const s = HomeSection.values;

    test('starts with the five sections Home always had', () {
      expect(HomeLayout.standard.sections, HomeSection.standard);
      expect(HomeLayout.standard.actions, QuickAction.values);
      expect(HomeLayout.standard.hidden, [
        HomeSection.spending,
        HomeSection.people,
        HomeSection.warranties,
        HomeSection.toPay,
        HomeSection.recurring,
        HomeSection.budgets,
      ]);
    });

    test('moves, hides and adds at the bottom', () {
      final moved = HomeLayout.standard.move(HomeSection.recent, 1);
      expect(moved.sections, [s[0], s[4], s[1], s[2], s[3]]);
      final hidden = moved.hide(HomeSection.accounts);
      expect(hidden.sections, isNot(contains(HomeSection.accounts)));
      expect(hidden.hidden.first, HomeSection.accounts);
      final added = hidden.show(HomeSection.people);
      expect(added.sections.last, HomeSection.people);
      expect(added.show(HomeSection.people), added);
      expect(added.isStandard, isFalse);
    });

    test('keeps at least two quick actions', () {
      var layout = HomeLayout.standard;
      for (final a in [
        QuickAction.invest,
        QuickAction.loan,
        QuickAction.transfer,
        QuickAction.income,
      ]) {
        layout = layout.toggle(a);
      }
      expect(layout.actions, [QuickAction.expense, QuickAction.income]);
      expect(layout.toggle(QuickAction.loan).actions, [
        QuickAction.expense,
        QuickAction.income,
        QuickAction.loan,
      ]);
    });

    test('survives a round trip; anything odd falls back', () {
      final layout = HomeLayout.standard
          .hide(HomeSection.recent)
          .show(HomeSection.warranties)
          .toggle(QuickAction.invest);
      expect(HomeLayout.decode(layout.encode()), layout);
      expect(HomeLayout.decode(''), HomeLayout.standard);
      expect(HomeLayout.decode('not json'), HomeLayout.standard);
      // A newer version's section, a repeat, and too few actions.
      final odd = HomeLayout.decode(
        '{"sections":["recent","goals","recent","summary"],'
        '"actions":["income"]}',
      );
      expect(odd.sections, [HomeSection.recent, HomeSection.summary]);
      expect(odd.actions, QuickAction.values);
    });
  });

  group('On Home', () {
    late AppDatabase db;
    late String cash;

    setUp(() async {
      db = await setUpTestApp();
      cash = (await db.accountsDao.balances()).first.account.id;
    });

    Future<void> start(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
    }

    Future<HomeLayout> stored(WidgetTester t) async => HomeLayout.decode(
      (await t.runAsync(() => db.settingsDao.read(SettingKey.homeLayout)))!,
    );

    Future<void> tap(WidgetTester t, String key) =>
        revealAndTap(t, find.byKey(Key(key)));

    testWidgets('hide a section, add another, and it stays that way', (
      t,
    ) async {
      final grocery = (await t.runAsync(
        () => db.categoriesDao.active(),
      ))!.firstWhere((c) => c.kind == CategoryKind.expense);
      await t.runAsync(
        () => TestLedger(
          db,
        ).expense(cash, 120000, categoryId: grocery.id, at: DateTime.now()),
      );
      await start(t);
      expect(find.byKey(const Key('homeSpending')), findsNothing);

      await tap(t, 'arrangeHome');
      await tap(t, 'hide-recent');
      expect(find.byKey(const Key('arrange-recent')), findsNothing);
      await tap(t, 'addToHome-spending');
      expect(find.byKey(const Key('arrange-spending')), findsOneWidget);
      // Done is also at the bottom, by Add to Home.
      await tap(t, 'homeArrangeDoneBottom');

      expect(find.byKey(const Key('homeSpending')), findsOneWidget);
      expect(find.text(grocery.name), findsWidgets);
      expect((await stored(t)).sections, [
        HomeSection.summary,
        HomeSection.quickActions,
        HomeSection.accounts,
        HomeSection.attention,
        HomeSection.spending,
      ]);

      // Reset puts the five back.
      await tap(t, 'arrangeHome');
      await t.fling(find.byType(Scrollable).first, const Offset(0, 3000), 3000);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('homeReset')));
      await t.pumpAndSettle();
      expect(await stored(t), HomeLayout.standard);
      expect(find.byKey(const Key('homeReset')), findsNothing);
    });

    testWidgets('a long-press on a section starts arranging; drag to move', (
      t,
    ) async {
      await start(t);
      await t.longPress(find.byKey(const Key('quickActions')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('homeArrangeDone')), findsOneWidget);

      // Quick actions dragged below Accounts.
      final handle = find.byKey(const Key('arrangeHandle-quickActions'));
      // By the height of Accounts, so the two swap.
      final by = t.getSize(find.byKey(const Key('arrange-accounts'))).height;
      final g = await t.startGesture(t.getCenter(handle));
      await t.pump(const Duration(milliseconds: 100));
      await g.moveBy(Offset(0, by / 2));
      await t.pump(const Duration(milliseconds: 100));
      await g.moveBy(Offset(0, by / 2 + 8));
      await t.pump(const Duration(milliseconds: 300));
      await g.up();
      await t.pumpAndSettle();
      expect((await stored(t)).sections.take(3), [
        HomeSection.summary,
        HomeSection.accounts,
        HomeSection.quickActions,
      ]);
    });

    testWidgets('choose quick actions, never fewer than two', (t) async {
      await start(t);
      await tap(t, 'arrangeHome');
      await tap(t, 'chooseActions');
      for (final a in ['invest', 'loan', 'transfer']) {
        await t.tap(find.byKey(Key('chooseAction-$a')));
        await t.pumpAndSettle();
      }
      // Two left: Income can't go.
      await t.tap(find.byKey(const Key('chooseAction-income')));
      await t.pumpAndSettle();
      expect((await stored(t)).actions, [
        QuickAction.expense,
        QuickAction.income,
      ]);
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      await tap(t, 'homeArrangeDone');
      expect(find.byKey(const Key('quickAction-expense')), findsOneWidget);
      expect(find.byKey(const Key('quickAction-invest')), findsNothing);
    });

    testWidgets('Needs attention leaves udhaar to the People section', (
      t,
    ) async {
      final ali = (await t.runAsync(() => db.peopleDao.create(name: 'Ali')))!;
      await t.runAsync(
        () => TestLedger(db).expense(cash, 500000, personId: ali),
      );
      await t.runAsync(
        () => db.settingsDao.write(
          SettingKey.homeLayout,
          HomeLayout.standard.show(HomeSection.people).encode(),
        ),
      );
      await t.runAsync(() => getIt<HomeLayoutCubit>().load());
      await start(t);
      await reveal(t, find.byKey(const Key('homePeople')));
      expect(find.byKey(const Key('receivable')), findsOneWidget);
      expect(find.byKey(const Key('needsAttention')), findsNothing);

      // Its title opens People over Home, so back comes home instead of
      // leaving the app.
      await t.tap(
        find.descendant(
          of: find.byKey(const Key('homePeople')),
          matching: find.text('People'),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(PeopleScreen), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(PeopleScreen), findsNothing);
      expect(find.byKey(const Key('homePeople')), findsOneWidget);
    });

    testWidgets('an added section with nothing in it says so', (t) async {
      await t.runAsync(
        () => db.settingsDao.write(
          SettingKey.homeLayout,
          HomeLayout.standard.show(HomeSection.warranties).encode(),
        ),
      );
      await t.runAsync(() => getIt<HomeLayoutCubit>().load());
      await start(t);
      await reveal(t, find.byKey(const Key('homeWarranties')));
      expect(find.text('Nothing here right now'), findsOneWidget);
    });

    testWidgets('the net worth card can be dragged', (t) async {
      await start(t);
      await tap(t, 'arrangeHome');
      await t.fling(find.byType(Scrollable).first, const Offset(0, 3000), 3000);
      await t.pumpAndSettle();
      final handle = find.byKey(const Key('arrangeHandle-summary'));
      final by = t
          .getSize(find.byKey(const Key('arrange-quickActions')))
          .height;
      final g = await t.startGesture(t.getCenter(handle));
      await t.pump(const Duration(milliseconds: 100));
      await g.moveBy(Offset(0, by / 2));
      await t.pump(const Duration(milliseconds: 100));
      // Lifted, the card still draws: no error in its place.
      expect(t.takeException(), isNull);
      expect(find.byType(ErrorWidget), findsNothing);
      await g.moveBy(Offset(0, by / 2 + 8));
      await t.pump(const Duration(milliseconds: 300));
      await g.up();
      await t.pumpAndSettle();
      expect((await stored(t)).sections.take(2), [
        HomeSection.quickActions,
        HomeSection.summary,
      ]);
    });
  });
}

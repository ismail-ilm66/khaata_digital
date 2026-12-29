import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:khaata_digital/features/settings/presentation/settings_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/amount_text.dart';
import 'package:khaata_digital/core/widgets/app_switch.dart';
import 'package:khaata_digital/core/widgets/app_sheet.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/accounts/presentation/accounts_screen.dart';
import 'package:khaata_digital/features/budgets/domain/budget.dart';
import 'package:khaata_digital/features/budgets/presentation/budgets_screen.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/people/presentation/people_screen.dart';
import 'package:khaata_digital/features/security/domain/device_auth.dart';
import 'package:khaata_digital/features/security/presentation/lock_cubit.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';
import 'package:khaata_digital/features/transactions/presentation/transactions_screen.dart';
import 'package:khaata_digital/features/transactions/presentation/widgets/entry_tile.dart';

import '../helpers/fake_device_auth.dart';
import '../helpers/test_app.dart';
import '../helpers/test_db.dart';
import '../helpers/ui.dart';

/// The owner's round of improvements after M7.
void main() {
  late AppDatabase db;
  late String cash;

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

  Finder tab(String label) =>
      find.descendant(of: find.byType(GlassNavBar), matching: find.text(label));

  bool masked(WidgetTester t, Key key) =>
      t.widget<AmountText>(find.byKey(key)).masked;

  group('balances', () {
    HideBalanceCubit hide() => getIt<HideBalanceCubit>();

    testWidgets('shown by default; the setting hides them on every start', (
      t,
    ) async {
      expect(SettingKey.hideBalance.defaultValue, 'false');
      await start(t);
      expect(masked(t, const Key('netWorth')), isFalse);

      // More → Settings → Hide balances: on at once, and saved.
      await t.tap(tab('More'));
      await t.pumpAndSettle();
      await revealAndTap(t, find.byKey(const Key('settingsTile')));
      await reveal(t, find.byKey(const Key('hideBalanceTile')));
      await t.tap(
        find.descendant(
          of: find.byKey(const Key('hideBalanceTile')),
          matching: find.byType(AppSwitch),
        ),
      );
      await t.pumpAndSettle();
      expect(hide().state.always, isTrue);
      expect(hide().state.masked, isTrue);

      // A peek with the eye, then the app is closed while showing…
      t.element(find.byType(SettingsScreen)).pop();
      await t.pumpAndSettle();
      await t.tap(tab('Home'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('hideBalance')));
      await t.pumpAndSettle();
      expect(masked(t, const Key('netWorth')), isFalse);
      expect(hide().state.always, isTrue, reason: 'a peek keeps the setting');

      // …and the next start is hidden again, spent and income too.
      await t.runAsync(hide().load);
      await t.pumpAndSettle();
      expect(masked(t, const Key('netWorth')), isTrue);
      expect(masked(t, const Key('spent')), isTrue);
      expect(
        t
            .widgetList<AmountText>(find.byType(AmountText))
            .where((a) => !a.masked),
        isEmpty,
        reason: 'nothing on Home shows',
      );
    });

    testWidgets('with the lock on, showing asks for Face ID first, and a '
        're-lock hides them again', (t) async {
      (getIt<DeviceAuth>() as FakeDeviceAuth).kind = BiometricKind.face;
      final lock = getIt<LockCubit>();
      await t.runAsync(() async {
        await lock.load();
        await lock.setPin('2580');
        await lock.setBiometric(true, reason: 'on');
        await lock.setLockAfter(Duration.zero);
        await hide().setAlways(true);
      });
      await start(t);
      await t.tap(find.byKey(const Key('hideBalance')));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pumpAndSettle();
      expect(masked(t, const Key('netWorth')), isFalse);

      // Hiding again never asks.
      final asked = (getIt<DeviceAuth>() as FakeDeviceAuth).asked.length;
      await t.tap(find.byKey(const Key('hideBalance')));
      await t.pumpAndSettle();
      expect(hide().state.masked, isTrue);
      expect((getIt<DeviceAuth>() as FakeDeviceAuth).asked, hasLength(asked));

      // Shown, then the app locks on its way back: hidden again.
      hide().show();
      lock
        ..backgrounded()
        ..foregrounded();
      await t.pump();
      expect(lock.state.locked, isTrue);
      expect(hide().state.masked, isTrue);
    });

    testWidgets('without fingerprint / face it asks for the PIN', (t) async {
      (getIt<DeviceAuth>() as FakeDeviceAuth).kind = null;
      await t.runAsync(() async {
        final lock = getIt<LockCubit>();
        await lock.load();
        await lock.setPin('2580');
        await hide().setAlways(true);
      });
      await start(t);
      await t.tap(find.byKey(const Key('hideBalance')));
      await t.pumpAndSettle();
      expect(find.text('Enter your current PIN'), findsOneWidget);
      Future<void> type(String pin) async {
        for (final d in pin.split('')) {
          await t.tap(find.byKey(Key('key-d$d')).last);
          await t.pump();
        }
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 600)),
        );
        await t.pumpAndSettle();
      }

      await type('1111');
      expect(hide().state.masked, isTrue, reason: 'wrong PIN');
      await type('2580');
      expect(hide().state.masked, isFalse);
    });
  });

  testWidgets('swiping to delete asks; Cancel keeps the entry', (t) async {
    await t.runAsync(
      () => TestLedger(db).expense(cash, 5000, at: DateTime.now().toUtc()),
    );
    await start(t);
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text('Transactions'),
      ),
    );
    await t.pumpAndSettle();
    await t.drag(find.byType(EntryTile), const Offset(-600, 0));
    await t.pumpAndSettle();
    expect(find.text('Delete this entry?'), findsOneWidget);
    await t.tap(find.byKey(const Key('cancelAction')));
    await t.pumpAndSettle();
    expect(find.byType(EntryTile), findsOneWidget);
  });

  testWidgets('Home: accounts sit right below the main card', (t) async {
    await start(t);
    final card = t.getBottomLeft(find.byKey(const Key('homeNetWorth'))).dy;
    final accounts = t.getTopLeft(find.text('Accounts')).dy;
    final recent = t.getTopLeft(find.text('Recent')).dy;
    expect(accounts, greaterThan(card));
    expect(accounts, lessThan(recent));
  });

  testWidgets('Home: section titles open their screens', (t) async {
    await t.runAsync(() => TestLedger(db).expense(cash, 5000));
    await start(t);
    expect(find.text('Manage'), findsNothing);
    await t.tap(find.byKey(const Key('section-Accounts')));
    await t.pumpAndSettle();
    expect(find.byType(AccountsScreen), findsOneWidget);
    t.element(find.byType(AccountsScreen)).pop();
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(const Key('homeSeeAll')));
    expect(find.byType(TransactionsScreen), findsOneWidget);
  });

  group('People tabs', () {
    late String ali;
    late String sara;
    late String zain;

    setUp(() async {
      final l = TestLedger(db);
      ali = await db.peopleDao.create(name: 'Ali');
      sara = await db.peopleDao.create(name: 'Sara');
      zain = await db.peopleDao.create(name: 'Zain');
      await db.peopleDao.create(name: 'Hamza'); // settled (nothing)
      await l.expense(cash, 500000, personId: ali); // Ali owes 5,000
      await l.expense(cash, 120000, personId: zain); // Zain owes 1,200
      await l.income(cash, 300000, personId: sara); // I owe Sara 3,000
    });

    List<String> listed(WidgetTester t) => [
      for (final e in find.byType(PersonTile).evaluate())
        (e.widget as PersonTile).summary.person.name,
    ];

    testWidgets('Home totals open their own tab', (t) async {
      await start(t);
      await revealAndTap(t, find.byKey(const Key('payable')));
      expect(listed(t), ['Sara']);
      t.element(find.byType(PeopleScreen)).pop();
      await t.pumpAndSettle();
      await revealAndTap(t, find.byKey(const Key('receivable')));
      expect(listed(t), ['Ali', 'Zain'], reason: 'largest first');
    });

    testWidgets('settled tab, search and sort', (t) async {
      await start(t);
      unawaited(
        t.element(find.byType(GlassNavBar)).push(Routes.peopleTab('settled')),
      );
      await t.pumpAndSettle();
      expect(listed(t), ['Hamza']);

      await t.tap(find.text("You'll receive"));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('peopleSearch')), 'zai');
      await t.pumpAndSettle();
      expect(listed(t), ['Zain']);
      await t.enterText(find.byKey(const Key('peopleSearch')), '');
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('peopleSort')));
      await t.pumpAndSettle();
      await t.tap(find.text('Smallest first'));
      await t.pumpAndSettle();
      expect(listed(t), ['Zain', 'Ali']);
    });
  });

  group('Home: this month', () {
    testWidgets('net worth leads with In / Out under the month (#157)', (
      t,
    ) async {
      await start(t);
      final now = DateTime.now();
      final thisMonth = DateFormat.yMMMM('en').format(now);
      expect(find.text(thisMonth), findsOneWidget);
      expect(find.byKey(const Key('netWorth')), findsOneWidget);
      expect(find.byKey(const Key('statIncome')), findsOneWidget);
      expect(find.byKey(const Key('statSpent')), findsOneWidget);
      expect(find.byKey(const Key('needsAttention')), findsNothing);
      expect(find.byKey(const Key('homeSetBudget')), findsOneWidget);
      expect(find.byKey(const Key('homeBudgets')), findsNothing);

      // Just the month: no picker (owner, #157).
      expect(find.byKey(const Key('pageTitleButton')), findsNothing);
    });

    testWidgets('an overall budget shows its bar; a full category needs '
        'attention', (t) async {
      final now = DateTime.now();
      await t.runAsync(() async {
        final id = getIt<BudgetCycleCubit>().state.idFor(now);
        final food = (await db.categoriesDao.active())
            .firstWhere((c) => c.name == 'Food & Drink')
            .id;
        final budgets = getIt<BudgetsRepository>();
        await budgets.set(id, Money.major(10000, Currency.pkr));
        await budgets.set(
          id,
          Money.major(1000, Currency.pkr),
          categoryId: food,
        );
        await TestLedger(
          db,
        ).expense(cash, 90000, categoryId: food, at: now.toUtc());
      });
      await start(t);
      // Amounts keep "Rs" and the number together with a no-break space.
      expect(
        find.text('Rs\u00a09,100 left this month'),
        findsOneWidget,
        reason: 'overall',
      );
      expect(find.text('Budget Rs\u00a010,000'), findsOneWidget);
      expect(find.byKey(const Key('homeBudgets')), findsOneWidget);
      expect(find.byKey(const Key('homeSetBudget')), findsNothing);
      await reveal(t, find.byKey(const Key('attentionBudget-Food & Drink')));
      expect(
        find.text('Rs\u00a0100 left'),
        findsOneWidget,
        reason: '90 % used',
      );
      await t.tap(find.byKey(const Key('attentionBudget-Food & Drink')));
      await t.pumpAndSettle();
      expect(find.byType(BudgetsScreen), findsOneWidget);
    });

    testWidgets('Spent / Income open the entries behind them', (t) async {
      final now = DateTime.now().toUtc();
      await t.runAsync(() async {
        final l = TestLedger(db);
        final ali = await db.peopleDao.create(name: 'Ali');
        final food = (await db.categoriesDao.active())
            .firstWhere((c) => c.name == 'Food & Drink')
            .id;
        await l.expense(cash, 120000, categoryId: food, at: now);
        await l.expense(cash, 50000, personId: ali, at: now); // udhaar
        await l.income(cash, 9000000, at: now);
        await l.expense(
          cash,
          70000,
          categoryId: food,
          at: now.subtract(const Duration(days: 400)),
        );
      });
      await start(t);

      Future<int> rowsFor(Key stat) async {
        await t.tap(find.byKey(stat));
        await t.pumpAndSettle();
        final n = find.byType(EntryTile).evaluate().length;
        t.element(find.byType(EntryTile).first).pop();
        await t.pumpAndSettle();
        return n;
      }

      expect(
        await rowsFor(const Key('statSpent')),
        1,
        reason:
            'no udhaar, '
            'nothing from another month',
      );
      expect(await rowsFor(const Key('statIncome')), 1);
    });
  });

  testWidgets('Accounts: every balance sits on the same right edge', (t) async {
    await t.runAsync(() async {
      final l = TestLedger(db);
      await l.account('Meezan Bank', opening: 25755000);
      await l.account('JazzCash', opening: 1000);
    });
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.accounts));
    await t.pumpAndSettle();
    final rights = {
      for (final name in ['Cash', 'Meezan Bank', 'JazzCash'])
        t
            .getRect(
              find.descendant(
                of: find.ancestor(
                  of: find.text(name),
                  matching: find.byType(InkWell),
                ),
                matching: find.byType(AmountText),
              ),
            )
            .right
            .round(),
    };
    expect(rights, hasLength(1), reason: 'right edges: $rights');
  });

  testWidgets('Add account shows the country\'s banks; switching saves it', (
    t,
  ) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.accounts));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addAccount')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('preset-hbl')), findsOneWidget);
    expect(find.text('Pakistan'), findsOneWidget);

    await t.tap(find.byKey(const Key('presetCountry')));
    await t.pumpAndSettle();
    // Every country is listed now (#221): search, as people would.
    await t.enterText(
      find.descendant(
        of: find.byType(SheetSearchField),
        matching: find.byType(TextField),
      ),
      'Emirates',
    );
    await t.pumpAndSettle();
    await t.tap(find.text('United Arab Emirates'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('preset-enbd')), findsOneWidget);
    expect(find.byKey(const Key('preset-hbl')), findsNothing);
    expect(
      await t.runAsync(() => db.settingsDao.read(SettingKey.country)),
      'AE',
    );
  });

  testWidgets('Add account offers a person too (email: people were '
      'accounts in Hysab Kytab)', (t) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.accounts));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addAccount')));
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(const Key('preset-person')));
    await t.enterText(find.byKey(const Key('personNameField')), 'Bilal');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('personSave')));
    await t.pumpAndSettle();
    // A person, not an account, and their page opens.
    expect(find.text('Bilal'), findsWidgets);
    final o = await t.runAsync(
      () => getIt<PeopleRepository>().watchOverview().first,
    );
    expect(o!.people.single.person.name, 'Bilal');
    expect(
      (await t.runAsync(
        () => db.accountsDao.balances(),
      ))!.map((b) => b.account.name),
      isNot(contains('Bilal')),
    );
  });
}

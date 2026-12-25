import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/l10n/gen/app_localizations.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/telemetry/telemetry.dart';
import 'package:khaata_digital/features/recurring/data/reminders.dart';
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/reminders/data/daily_reminders.dart';
import 'package:khaata_digital/features/reminders/domain/nudges.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/presentation/form/entry_editor_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_reminders.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_repos.dart';
import '../../helpers/ui.dart';

/// Reminders to add spending, from the database to the notifications
/// (DECISIONS #165).
void main() {
  group('the service', () {
    late TestRepos r;
    late DailyReminders daily;
    // Monday 30 November 2026, 10 am.
    var now = DateTime(2026, 11, 30, 10);

    setUp(() {
      r = TestRepos();
      now = DateTime(2026, 11, 30, 10);
      daily = DailyReminders.at(r.db, r.settings, r.reminders, () => now);
    });
    tearDown(() => r.close());

    /// An expense saved at [at] (its created time, which the habit is
    /// learned from).
    Future<void> saved(DateTime at) async {
      final id = await r.transactions.save(
        EntryDraft(
          type: TransactionType.expense,
          amount: Money.major(100, Currency.pkr),
          occurredAt: at,
          accountId: await r.cashId(),
          categoryId: await r.categoryId('Grocery'),
        ),
      );
      await r.db.customUpdate(
        'UPDATE transactions SET created_at = ? WHERE id = ?',
        variables: [
          Variable.withInt(at.millisecondsSinceEpoch),
          Variable.withString(id),
        ],
      );
    }

    List<Nudge> last() => r.reminders.nudgeSyncs.last;

    test('brand new: "Start with today", from the first run', () async {
      await daily.sync();
      expect(last().first.kind, NudgeKind.first);
      expect(last().first.at, DateTime(2026, 11, 30, 21));
      expect(
        await r.settings.read(SettingKey.firstOpened),
        '${now.millisecondsSinceEpoch}',
      );
      // The first run stays put.
      now = now.add(const Duration(days: 2));
      await daily.sync();
      expect(last().first.at, DateTime(2026, 12, 3, 21), reason: 'day 4');
    });

    test('added today: tomorrow, at the learned time', () async {
      for (var d = 1; d <= 6; d++) {
        await saved(DateTime(2026, 11, 30 - d, 19, 40));
      }
      await saved(DateTime(2026, 11, 30, 9));
      await daily.sync();
      // Usually done by 7:40 pm → around 8:30 pm (an hour later, rounded).
      expect(last().first.at, DateTime(2026, 12, 1, 20, 30));
      expect(last().first.kind, NudgeKind.daily);
      expect((await daily.settings()).learned, 20 * 60 + 30);
    });

    test('away for months still counts from the last entry', () async {
      await saved(DateTime(2026, 6, 1, 20));
      await daily.sync();
      expect(last(), isNotEmpty);
      expect(last().every((n) => n.kind == NudgeKind.lapsed), isTrue);
      expect(last().first.since, DateTime(2026, 6, 1));
    });

    test('a picked time; turning it off clears them all', () async {
      await daily.setTime(7 * 60 + 45);
      expect(
        last().first.at,
        DateTime(2026, 11, 30, 7, 45).add(const Duration(days: 1)),
        reason: '7:45 am today has passed',
      );
      expect((await daily.settings()).fixed, 7 * 60 + 45);

      await daily.setOn(false);
      expect(last(), isEmpty);
      expect((await daily.settings()).on, isFalse);
      await daily.sync();
      expect(last(), isEmpty);
    });

    test('a saved entry re-plans', () async {
      final sub = daily.follow();
      addTearDown(sub.cancel);
      await pumpEventQueue();
      expect(last().first.kind, NudgeKind.first);
      await saved(DateTime(2026, 11, 30, 9));
      await pumpEventQueue();
      expect(last().first.kind, NudgeKind.daily);
      expect(last().first.at.day, 1, reason: 'not today: something added');
    });

    test('permission: asked once, after the first save', () async {
      await daily.askPermissionOnce();
      await daily.askPermissionOnce();
      expect(r.reminders.permissionRequests, 1);
    });

    test('not asked while reminders are off', () async {
      await r.settings.write(SettingKey.dailyReminder, 'false');
      await daily.askPermissionOnce();
      expect(r.reminders.permissionRequests, 0);
    });

    test('not asked when the phone already allows them', () async {
      r.reminders.allowed = true;
      expect(await daily.askPermissionOnce(), isNull);
      expect(r.reminders.permissionRequests, 0);
    });

    test('refused for good: Allow opens the phone\'s settings', () async {
      r.reminders.refuses = true;
      expect(await daily.allowNotifications(), isFalse);
      expect(r.reminders.settingsOpened, 1);
      r.reminders.refuses = false;
      expect(await daily.allowNotifications(), isTrue);
      expect(r.reminders.settingsOpened, 1);
    });

    test(
      'a "no" in the dialog is respected: no settings page after it',
      () async {
        r.reminders
          ..refuses = true
          ..answersAfter = const Duration(milliseconds: 700);
        expect(await daily.allowNotifications(), isFalse);
        expect(r.reminders.permissionRequests, 1);
        expect(r.reminders.settingsOpened, 0);
      },
    );
  });

  group('the wording', () {
    final at = DateTime(2026, 12, 3, 21);

    test('takes turns, and a lapsed one names the day', () async {
      final en = lookupAppLocalizations(const Locale('en'));
      await initializeDateFormatting('en');
      expect(
        nudgeText(Nudge(at, NudgeKind.daily), en).$1,
        'Anything spent today?',
      );
      expect(
        nudgeText(Nudge(at, NudgeKind.daily, variant: 1), en).$1,
        "Today's spending",
      );
      expect(
        nudgeText(
          Nudge(at, NudgeKind.lapsed, since: DateTime(2026, 11, 30)),
          en,
        ).$1,
        'Nothing added since Monday',
      );
      expect(
        nudgeText(
          Nudge(at, NudgeKind.lapsed, since: DateTime(2026, 10, 2)),
          en,
        ).$1,
        'Nothing added since Oct 2',
      );
      expect(
        nudgeText(Nudge(at, NudgeKind.lapsed, variant: 2), en).$1,
        'Still tracking?',
      );
    });

    test('in Urdu too', () async {
      final ur = lookupAppLocalizations(const Locale('ur'));
      await initializeDateFormatting('ur');
      final (title, body) = nudgeText(
        Nudge(at, NudgeKind.lapsed, since: DateTime(2026, 11, 30)),
        ur,
      );
      expect(title, endsWith('سے کچھ نہیں لکھا'));
      expect(body, isNotEmpty);
    });
  });

  group('in the app', () {
    late FakeReminderScheduler reminders;

    setUp(() async {
      await setUpTestApp();
      reminders = getIt<ReminderScheduler>() as FakeReminderScheduler;
    });

    Future<void> start(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
      await waitFor(t, find.byType(GlassNavBar));
    }

    testWidgets('planned on start; a tap opens Add; both are reported', (
      t,
    ) async {
      final sent = getIt<Telemetry>() as SilentTelemetry;
      await start(t);
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump();
      expect(reminders.nudgeSyncs, isNotEmpty);
      expect(
        sent.sent,
        contains('notification_permission {granted: yes, where: home}'),
      );

      reminders.taps.add(
        const ReminderTap(ReminderKind.nudge, nudge: NudgeKind.lapsed),
      );
      await t.pumpAndSettle();
      expect(find.byType(EntryEditorScreen), findsOneWidget);
      expect(
        sent.sent,
        contains('reminder_opened {kind: nudge, nudge: lapsed}'),
      );

      // Added from the reminder: the measure of whether it helps.
      await t.enterText(find.byKey(const Key('amountField')), '250');
      await t.tap(find.byKey(const Key('account-Cash')));
      await t.tap(find.byKey(const Key('category-Grocery')));
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('saveEntry')));
      for (var i = 0; i < 10; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(
        sent.sent,
        contains(startsWith('entry_added {type: expense, via: reminder,')),
      );
    });

    testWidgets('after the tour, Home asks for the permission once', (t) async {
      await start(t);
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump();
      expect(reminders.permissionRequests, 1);
    });

    testWidgets('blocked notifications: Settings says so; Allow opens the '
        "phone's settings", (t) async {
      reminders.refuses = true;
      await start(t);
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.settings));
      await t.pumpAndSettle();
      await waitFor(t, find.byKey(const Key('notificationsOff')));
      await t.tap(find.byKey(const Key('notificationsOff')));
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pumpAndSettle();
      expect(reminders.settingsOpened, 1);

      // Allowed there, then back in the app: the line goes.
      reminders
        ..refuses = false
        ..allowed = true;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        t.binding.handleAppLifecycleStateChanged(state);
      }
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('notificationsOff')), findsNothing);
    });

    testWidgets('Settings: on by default; off hides the time', (t) async {
      await start(t);
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.settings));
      await t.pumpAndSettle();
      await waitFor(t, find.byKey(const Key('dailyReminderTimeTile')));
      expect(find.text('9:00 PM'), findsOneWidget);

      await t.tap(
        find.descendant(
          of: find.byKey(const Key('dailyReminderTile')),
          matching: find.byType(Switch),
        ),
      );
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('dailyReminderTimeTile')), findsNothing);
      expect(reminders.nudgeSyncs.last, isEmpty);
    });
  });
}

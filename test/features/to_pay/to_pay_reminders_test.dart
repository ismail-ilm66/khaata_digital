import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/recurring/data/reminders.dart';
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/to_pay/domain/planned_payment.dart';
import 'package:khaata_digital/features/to_pay/presentation/to_pay_screen.dart';

import '../../helpers/fake_reminders.dart';
import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// To pay items remind at 9 am on the day they're due (DECISIONS #152).
void main() {
  PlannedPayment item({
    CalendarDay? due,
    bool remind = true,
    DateTime? paidAt,
  }) => PlannedPayment(
    id: 'p1',
    title: 'Internet',
    amount: Money.major(3500, Currency.pkr),
    dueOn: due,
    remind: remind,
    paidAt: paidAt,
  );

  group('when it fires', () {
    final now = DateTime(2026, 11, 26, 14);

    test('9 am on the due day', () {
      expect(
        toPayReminderTimeFor(item(due: const CalendarDay(2026, 11, 28)), now),
        DateTime(2026, 11, 28, 9),
      );
    });

    test('never when off, paid, undated or that morning has passed', () {
      const later = CalendarDay(2026, 11, 28);
      expect(toPayReminderTimeFor(item(due: later, remind: false), now), null);
      expect(
        toPayReminderTimeFor(item(due: later, paidAt: now.toUtc()), now),
        isNull,
      );
      expect(toPayReminderTimeFor(item(), now), isNull);
      expect(
        toPayReminderTimeFor(item(due: const CalendarDay(2026, 11, 26)), now),
        isNull,
        reason: 'due today, but 9 am is gone',
      );
    });

    test('its own ids, apart from recurring ones', () {
      expect(toPayReminderIdFor('x'), isNot(reminderIdFor('x')));
      expect(toPayReminderIdFor('x'), toPayReminderIdFor('x'));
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
    }

    ToPayRepository repo() => getIt<ToPayRepository>();
    final soon = CalendarDay.of(DateTime.now().add(const Duration(days: 3)));

    Future<String> add(
      WidgetTester t,
      String title, {
      CalendarDay? due,
      bool remind = true,
    }) async => (await t.runAsync(
      () => repo().add(
        PlannedPaymentDraft(
          title: title,
          amount: Money.major(3500, Currency.pkr),
          dueOn: due,
          remind: remind,
        ),
      ),
    ))!;

    testWidgets('every change to the list re-schedules', (t) async {
      final id = await add(t, 'Internet', due: soon);
      await start(t);
      await waitFor(t, find.byType(GlassNavBar));
      expect(reminders.toPaySyncs.last.single.id, id);
      expect(reminders.toPaySyncs.last.single.remind, isTrue);

      await t.runAsync(() => repo().markPaid(id));
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      expect(reminders.toPaySyncs.last, isEmpty, reason: 'paid: no reminder');
    });

    testWidgets('a dated item shows Remind me, on; turning it off saves', (
      t,
    ) async {
      final id = await add(t, 'Internet', due: soon);
      await start(t);
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.toPay));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('toPay-Internet')));
      await t.pumpAndSettle();

      final remind = find.byKey(const Key('toPayRemind'));
      expect(remind, findsOneWidget);
      expect(t.widget<SwitchListTile>(remind).value, isTrue);
      await t.tap(remind);
      await t.pump();
      await t.tap(find.byKey(const Key('toPaySave')));
      await t.pumpAndSettle();

      final saved = (await t.runAsync(() => repo().watchOpen().first))!;
      expect(saved.singleWhere((p) => p.id == id).remind, isFalse);
    });

    testWidgets('no date, no Remind me; turning one on asks permission', (
      t,
    ) async {
      await add(t, 'Internet', due: soon, remind: false);
      await add(t, 'Gift');
      reminders.allowed = true; // Only the switch asks here, not Home.
      await start(t);
      unawaited(t.element(find.byType(GlassNavBar)).push(Routes.toPay));
      await t.pumpAndSettle();

      // The undated one has nothing to remind about.
      await t.tap(find.byKey(const Key('toPay-Gift')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('toPayRemind')), findsNothing);
      Navigator.of(t.element(find.byKey(const Key('toPaySave')))).pop();
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('toPay-Internet')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('toPayRemind')));
      await t.pump();
      await t.tap(find.byKey(const Key('toPaySave')));
      await t.pumpAndSettle();
      expect(reminders.permissionRequests, 1);
    });

    testWidgets('tapping a reminder opens To pay', (t) async {
      await start(t);
      reminders.taps.add(const ReminderTap(ReminderKind.toPay));
      await t.pumpAndSettle();
      expect(find.byType(ToPayScreen), findsOneWidget);
    });
  });
}

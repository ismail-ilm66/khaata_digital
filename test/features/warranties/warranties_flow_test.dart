import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/telemetry/telemetry.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

import '../../helpers/fake_reminders.dart';
import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// Warranties end to end: from an expense's Add more, on their own from
/// More → Warranties, grouped by how soon they end, opened, deleted, and
/// reminded about (DECISIONS #202).
void main() {
  setUp(() async {
    await setUpTestApp();
  });

  WarrantiesRepository repo() => getIt<WarrantiesRepository>();
  List<String> sent() => (getIt<Telemetry>() as SilentTelemetry).sent;
  final today = CalendarDay.of(DateTime.now());

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 1920); // 360 × 640
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  Future<void> open(WidgetTester t, String route) async {
    unawaited(t.element(find.byType(GlassNavBar)).push(route));
    await t.pumpAndSettle();
  }

  Future<String> add(
    WidgetTester t,
    String item, {
    required CalendarDay end,
  }) async => (await t.runAsync(
    () => repo().add(
      WarrantyDraft(item: item, start: end.addMonths(-24), pickedEnd: end),
    ),
  ))!;

  testWidgets('from an expense: Add more → Warranty, saved with it', (t) async {
    await start(t);
    await t.tap(find.bySemanticsLabel('Add'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('amountField')), '85000');
    await t.tap(find.byKey(const Key('account-Cash')));
    await t.tap(find.byKey(const Key('category-Food & Drink')));
    await t.pumpAndSettle();

    await revealAndTap(t, find.byKey(const Key('warrantyChip')));
    expect(find.byKey(const Key('warrantyEndsLine')), findsOneWidget);
    expect(find.textContaining("we'll remind you"), findsOneWidget);
    await t.tap(find.byKey(const Key('warrantyLength-24')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('warrantyItem')), 'Fridge');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('warrantyDone')));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('warrantyChip')),
        matching: find.text('2 years'),
      ),
      findsOneWidget,
    );

    await t.tap(find.byKey(const Key('saveEntry')));
    await waitFor(t, find.byType(GlassNavBar));
    final w = (await t.runAsync(() => repo().watchAll().first))!.single;
    expect(w.item, 'Fridge');
    expect(w.months, 24);
    expect(w.start, today);
    expect(w.isLinked, isTrue);
    expect(w.price?.minor, 8500000);
    expect(sent(), contains('warranty_added {source: expense}'));
    expect(
      (getIt<ReminderScheduler>() as FakeReminderScheduler).permissionRequests,
      greaterThan(0),
    );

    // The entry shows it and opens it.
    await open(t, Routes.entry(w.transactionId!));
    await revealAndTap(t, find.byKey(const Key('entryWarranty')));
    expect(find.byKey(const Key('warrantyEnds')), findsOneWidget);
    expect(find.text('Fridge'), findsWidgets);
  });

  testWidgets('on its own: empty at first, then added from +', (t) async {
    await start(t);
    await open(t, Routes.warranties);
    expect(find.byKey(const Key('addFirstWarranty')), findsOneWidget);

    await t.tap(find.byKey(const Key('addWarranty')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('warrantyItem')), 'Washing machine');
    await t.enterText(find.byKey(const Key('warrantyShop')), 'Al-Fatah');
    await t.enterText(find.byKey(const Key('warrantyPrice')), '65000');
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(const Key('warrantyLength-6')));
    await revealAndTap(t, find.byKey(const Key('warrantySave')));
    await waitFor(t, find.byKey(const Key('warranty-Washing machine')));

    expect(
      find.descendant(
        of: find.byKey(const Key('warrantiesActive')),
        matching: find.byKey(const Key('warranty-Washing machine')),
      ),
      findsOneWidget,
    );
    final w = (await t.runAsync(() => repo().watchAll().first))!.single;
    expect(w.shop, 'Al-Fatah');
    expect(w.price?.minor, 6500000);
    expect(w.end, today.addMonths(6));
    expect(sent(), contains('warranty_added {source: standalone}'));
  });

  testWidgets('an item needs a name', (t) async {
    await start(t);
    await open(t, Routes.warranties);
    await t.tap(find.byKey(const Key('addWarranty')));
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(const Key('warrantySave')));
    expect(find.text('Name the item'), findsOneWidget);
    expect(await t.runAsync(() => repo().watchAll().first), isEmpty);
  });

  testWidgets('grouped: ending soon, active, ended; pills say how long', (
    t,
  ) async {
    await add(t, 'Iron', end: today.addDays(5));
    await add(t, 'TV', end: today.addMonths(14));
    await add(t, 'Old fan', end: today.addDays(-3));
    await start(t);
    final nav = t.element(find.byType(GlassNavBar));
    await open(t, Routes.warranties);

    Finder inGroup(String group, String item) => find.descendant(
      of: find.byKey(Key(group)),
      matching: find.byKey(Key('warranty-$item')),
    );
    expect(inGroup('warrantiesEndingSoon', 'Iron'), findsOneWidget);
    expect(inGroup('warrantiesActive', 'TV'), findsOneWidget);
    await reveal(t, find.byKey(const Key('warrantiesEnded')));
    expect(inGroup('warrantiesEnded', 'Old fan'), findsOneWidget);
    expect(find.text('5 days left'), findsOneWidget);
    expect(find.text('1 year 2 months'), findsOneWidget);
    expect(find.text('Ended'), findsWidgets);

    // More shows what's ending soon.
    nav.go(Routes.more);
    await t.pumpAndSettle();
    await reveal(t, find.byKey(const Key('warrantiesTile')));
    expect(find.text('1 ending soon'), findsOneWidget);
  });

  testWidgets('opened, edited and deleted', (t) async {
    final id = await add(t, 'Iron', end: today.addMonths(3));
    await start(t);
    await open(t, Routes.warranties);
    await t.tap(find.byKey(const Key('warranty-Iron')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('warrantyEnds')), findsOneWidget);

    await revealAndTap(t, find.byKey(const Key('editWarranty')));
    await t.enterText(find.byKey(const Key('warrantyItem')), 'Steam iron');
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(const Key('warrantySave')));
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pumpAndSettle();
    expect(
      (await t.runAsync(() => repo().watchOne(id).first))!.item,
      'Steam iron',
    );

    await revealAndTap(t, find.byKey(const Key('deleteWarranty')));
    await t.tap(find.byKey(const Key('confirmAction')));
    await waitFor(t, find.byKey(const Key('addFirstWarranty')));
    expect(await t.runAsync(() => repo().watchAll().first), isEmpty);
  });

  testWidgets('reminders follow the list; a tap opens the warranty', (t) async {
    final reminders = getIt<ReminderScheduler>() as FakeReminderScheduler;
    final id = await add(t, 'Iron', end: today.addMonths(3));
    await start(t);
    await waitFor(t, find.byType(GlassNavBar));
    expect(reminders.warrantySyncs.last.single.id, id);

    await t.runAsync(() => repo().remove(id));
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(reminders.warrantySyncs.last, isEmpty);

    final other = await add(t, 'TV', end: today.addMonths(20));
    reminders.taps.add(ReminderTap(ReminderKind.warranty, id: other));
    await waitFor(t, find.byKey(const Key('warrantyEnds')));
    expect(find.text('TV'), findsWidgets);
    expect(sent(), contains('reminder_opened {kind: warranty}'));
  });
}

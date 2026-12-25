import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/telemetry/telemetry.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';

import '../helpers/fake_reminders.dart';
import '../helpers/test_app.dart';
import '../helpers/ui.dart';

/// Usage reports say what kind of thing happened, never whose or how much
/// (DECISIONS #153).
void main() {
  late SilentTelemetry sent;

  setUp(() async {
    await setUpTestApp();
    sent = getIt<Telemetry>() as SilentTelemetry;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  testWidgets('screens are named by route template, never by id', (t) async {
    final id = (await t.runAsync(
      () => getIt<PeopleRepository>().create(
        'Ali',
        opening: Money.major(5000, Currency.pkr),
      ),
    ))!;
    await start(t);
    expect(sent.sent, contains('screen ${Routes.home}'));

    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.person(id)));
    await t.pumpAndSettle();
    expect(sent.sent.last, 'screen /people/:id');
    expect(sent.sent.join('\n'), isNot(contains(id)));
    expect(sent.sent.join('\n'), isNot(contains('Ali')));
  });

  testWidgets('a quick action and a saved entry report only their kind', (
    t,
  ) async {
    await start(t);
    await revealAndTap(t, find.byKey(const Key('quickAction-expense')));
    expect(sent.sent, contains('quick_action {tile: expense}'));

    await t.enterText(find.byKey(const Key('amountField')), '1250');
    await t.tap(find.byKey(const Key('account-Cash')));
    await t.tap(find.byKey(const Key('category-Food & Drink')));
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saveEntry')));
    await t.pumpAndSettle();
    final added = sent.sent.firstWhere((e) => e.startsWith('entry_added'));
    expect(added, startsWith('entry_added {type: expense, seconds: '));
    expect(added, contains('has_note: no'));
    expect(added, contains('backdated: no'));
    expect(sent.sent.join('\n'), isNot(contains('1250')));
    expect(sent.sent.join('\n'), isNot(contains('1,250')));
  });

  testWidgets('sorting and opening a reminder report how, not what', (t) async {
    await start(t);
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text('Transactions'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sortEntries')));
    await t.pumpAndSettle();
    await t.tap(find.text('Largest first'));
    await t.pumpAndSettle();
    expect(sent.sent, contains('sort_used {how: largest}'));

    (getIt<ReminderScheduler>() as FakeReminderScheduler).taps.add(
      const ReminderTap(ReminderKind.toPay),
    );
    await t.pumpAndSettle();
    expect(sent.sent, contains('reminder_opened {kind: toPay}'));
  });

  testWidgets('the welcome reports whether it was skipped', (t) async {
    await setUpTestApp(welcome: true);
    sent = getIt<Telemetry>() as SilentTelemetry;
    await start(t);
    await t.tap(find.byKey(const Key('onboardingSkip')));
    await t.pumpAndSettle();
    expect(sent.sent, contains('onboarding_step {step: 1, name: promise}'));
    expect(sent.sent, contains('onboarding_done {how: skipped, step: 1}'));
  });
}

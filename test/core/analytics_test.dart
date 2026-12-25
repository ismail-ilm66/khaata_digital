import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/telemetry/telemetry.dart';
import 'package:khaata_digital/core/telemetry/usage_profile.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';

import '../helpers/test_app.dart';
import '../helpers/test_db.dart';

/// Analytics for insight (DECISIONS #196): who uses the app (user
/// properties), how a new user gets going (milestones), what's changed
/// and opened, and never the user's content.
void main() {
  late SilentTelemetry sent;
  late SettingsRepository settings;
  late AppDatabase db;

  setUp(() async {
    db = await setUpTestApp();
    sent = getIt<Telemetry>() as SilentTelemetry;
    settings = getIt<SettingsRepository>();
  });

  test('a changed setting is reported with its user property', () async {
    await settings.write(SettingKey.themeMode, 'dark');
    expect(sent.sent, ['setting_changed {setting: theme, value: dark}']);
    expect(sent.properties['theme'], 'dark');

    // The same value again isn't a change.
    await settings.write(SettingKey.themeMode, 'dark');
    expect(sent.sent, hasLength(1));
  });

  test('private settings never leave the phone', () async {
    await settings.write(SettingKey.reportName, 'Ayesha Khan');
    await settings.write(SettingKey.lockPin, '1000:salt:hash');
    expect(sent.sent, isEmpty);

    await settings.write(SettingKey.driveAccount, 'ayesha@example.com');
    expect(sent.sent, [
      'setting_changed {setting: drive_account, value: connected}',
    ]);
    expect(sent.properties['drive_backup'], 'connected');
    final all = '${sent.sent} ${sent.properties}';
    expect(all, isNot(contains('ayesha')));
    expect(all, isNot(contains('Ayesha')));
  });

  test('the profile describes the user in rough sizes', () async {
    final l = TestLedger(db);
    final hbl = await l.account('HBL', opening: 100000);
    for (var i = 0; i < 12; i++) {
      await l.expense(hbl, 1000 + i);
    }
    await settings.write(SettingKey.locale, 'ur');
    await getIt<UsageProfile>().refresh();
    expect(sent.properties, containsPair('entries', '10-49'));
    expect(sent.properties, containsPair('accounts', '2-3'));
    expect(sent.properties, containsPair('people', '0'));
    expect(sent.properties, containsPair('app_language', 'ur'));
    expect(sent.properties, containsPair('uses_budgets', 'no'));
    expect(sent.properties, containsPair('install_age', 'day 0'));
  });

  test('milestones: once each, never for what was already there', () async {
    final l = TestLedger(db);
    final cash = await l.account('Wallet', opening: 0);
    final profile = getIt<UsageProfile>();
    String milestones() =>
        sent.sent.where((e) => !e.startsWith('setting_changed')).join(' | ');

    // An existing user updating: what they've done isn't news.
    await l.expense(cash, 500);
    await profile.checkMilestones();
    expect(milestones(), isEmpty);

    for (var i = 0; i < 9; i++) {
      await l.expense(cash, 100);
    }
    await profile.checkMilestones();
    expect(milestones(), 'entries_10 {days_since_install: 0}');

    await profile.checkMilestones();
    expect(milestones(), 'entries_10 {days_since_install: 0}', reason: 'once');

    // An import or restore: counts jump without the user adding.
    for (var i = 0; i < 45; i++) {
      await l.expense(cash, 100);
    }
    await profile.checkMilestones(null, true);
    await profile.checkMilestones();
    expect(milestones(), 'entries_10 {days_since_install: 0}');
  });

  test('a brand-new user gets first_entry', () async {
    final profile = getIt<UsageProfile>();
    await profile.checkMilestones();
    final l = TestLedger(db);
    final cash = await l.account('Wallet', opening: 0);
    await l.expense(cash, 500);
    await profile.checkMilestones();
    expect(sent.sent, contains('first_entry {days_since_install: 0}'));
  });

  test('screens get readable names', () {
    expect(screenClassFor('/account/:id'), 'Account');
    expect(screenClassFor('/home'), 'Home');
    expect(
      screenClassFor('/new-thing/:id/more_stuff'),
      'New thing · More stuff',
    );
  });

  testWidgets('a named sheet counts as a screen while open', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.accounts));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addAccount')));
    await t.pumpAndSettle();
    expect(sent.sent.last, 'sheet add_account');
    await t.tapAt(const Offset(20, 40));
    await t.pumpAndSettle();
    expect(sent.sent.last, 'sheet closed');
  });
}

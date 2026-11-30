import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/update/app_update.dart';
import 'package:khaata_digital/core/update/update_offer.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';

import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';

import '../helpers/fake_reminders.dart';
import '../helpers/test_app.dart';

/// A newer version on Google Play is offered gently (DECISIONS #162).
void main() {
  late AppDatabase db;
  late NoAppUpdate update;

  setUp(() async {
    db = await setUpTestApp();
    update = getIt<AppUpdate>() as NoAppUpdate;
    // Notifications already allowed: Home's one-time ask stays away.
    (getIt<ReminderScheduler>() as FakeReminderScheduler).allowed = true;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    // The database answers in real time; screens settle in fake time.
    for (var i = 0; i < 10; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpAndSettle();
  }

  testWidgets('nothing newer: no sheet', (t) async {
    await start(t);
    expect(find.byKey(const Key('updateOffer')), findsNothing);
  });

  testWidgets('Update downloads it, then Restart installs it', (t) async {
    update.newer = true;
    await start(t);
    expect(find.text('A new version is ready'), findsOneWidget);
    await t.tap(find.byKey(const Key('updateOfferYes')));
    for (var i = 0; i < 5; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(update.downloads, 1);
    expect(find.text('Update downloaded'), findsOneWidget);
    await t.tap(find.text('Restart'));
    await t.pump();
    expect(update.installs, 1);
  });

  testWidgets('Not now waits $updateSnooze; never on the first-run tour', (
    t,
  ) async {
    update.newer = true;
    await start(t);
    await t.tap(find.byKey(const Key('updateOfferLater')));
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    final next = int.parse(
      (await t.runAsync(() => db.settingsDao.read(SettingKey.updateNextAsk)))!,
    );
    expect(
      next,
      greaterThan(
        DateTime.now().add(const Duration(days: 2)).millisecondsSinceEpoch,
      ),
    );
    expect(update.downloads, 0);
  });

  testWidgets('a first launch shows the tour, not the offer', (t) async {
    update.newer = true;
    await t.runAsync(() => db.settingsDao.write(SettingKey.tourDone, 'false'));
    await start(t);
    expect(find.byKey(const Key('updateOffer')), findsNothing);
    expect(find.byKey(const Key('coachCallout')), findsOneWidget);
  });
}

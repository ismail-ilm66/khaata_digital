import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/l10n/gen/app_localizations.dart';
import 'package:khaata_digital/features/recurring/data/reminders.dart';

/// Crashlytics: "permissionRequestInProgress" — two permission requests
/// at once crashed the app (DECISIONS #171).
void main() {
  late int asked;
  late Completer<bool> dialog;

  LocalReminderScheduler scheduler(Future<bool> Function() ask) =>
      LocalReminderScheduler(
        FlutterLocalNotificationsPlugin(),
        () async => lookupAppLocalizations(const Locale('en')),
        ask: ask,
      );

  setUp(() {
    asked = 0;
    dialog = Completer<bool>();
  });

  test(
    'a second request while the dialog is up waits for its answer',
    () async {
      final s = scheduler(() {
        asked++;
        return dialog.future;
      });
      final first = s.requestPermission();
      final second = s.requestPermission();
      dialog.complete(true);
      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(asked, 1, reason: 'Android was asked once');

      // Answered: the next request asks again.
      dialog = Completer<bool>()..complete(false);
      expect(await s.requestPermission(), isFalse);
      expect(asked, 2);
    },
  );

  test('a refusal from the platform is "not allowed", not a crash', () async {
    final s = scheduler(
      () async => throw PlatformException(
        code: 'permissionRequestInProgress',
        message: 'Another permission request is already in progress',
      ),
    );
    expect(await s.requestPermission(), isFalse);
  });
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di/injection.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import '../domain/nudges.dart';

/// The Settings rows: on or off, the time picked (minutes of the day, null
/// = learned) and the time learned so far (null until there's enough).
/// [allowed]: the phone lets the app show notifications.
typedef DailyReminderSettings = ({
  bool on,
  int? fixed,
  int? learned,
  bool allowed,
});

/// Reminders to add spending (DECISIONS #165): reads when entries were
/// saved, plans with [planNudges] and hands the plan to the notifications.
/// Runs again whenever entries change, the app comes back, a setting
/// changes, and in the background job.
/// [DailyReminders.askPermissionOnce], reporting the answer as
/// `notification_permission {granted, where}`. True when it asked.
Future<bool> askNotificationsOnce(String where) async {
  final granted = await getIt<DailyReminders>().askPermissionOnce();
  if (granted == null) return false;
  getIt<Telemetry>().event('notification_permission', {
    'granted': granted ? 'yes' : 'no',
    'where': where,
  });
  return true;
}

@lazySingleton
class DailyReminders {
  DailyReminders(this._db, this._settings, this._reminders)
    : _now = DateTime.now;

  @visibleForTesting
  DailyReminders.at(this._db, this._settings, this._reminders, this._now);

  final AppDatabase _db;
  final SettingsRepository _settings;
  final ReminderScheduler _reminders;
  final DateTime Function() _now;

  /// How far back the habit is learned from.
  static const _history = Duration(days: 60);

  Future<DailyReminderSettings> settings() async => (
    on: await _settings.read(SettingKey.dailyReminder) != 'false',
    fixed: int.tryParse(await _settings.read(SettingKey.dailyReminderTime)),
    learned: learnedMinute(await _added()),
    allowed: await notificationsAllowed(),
  );

  /// Turning it on asks for the notification permission (if the phone
  /// hasn't given it, nothing would show).
  Future<void> setOn(bool on) async {
    await _settings.write(SettingKey.dailyReminder, '$on');
    if (on) {
      await _settings.write(SettingKey.notificationsAsked, 'true');
      try {
        await _reminders.requestPermission();
      } catch (_) {}
    }
    await sync();
  }

  /// [minute] of the day, or null for the learned time.
  Future<void> setTime(int? minute) async {
    await _settings.write(SettingKey.dailyReminderTime, '${minute ?? ''}');
    await sync();
  }

  /// Saves of the last [_history]; with none, the newest save ever (a
  /// long absence still counts from it).
  Future<List<DateTime>> _added() async {
    final dao = _db.transactionsDao;
    final recent = await dao.addedSince(_now().subtract(_history)).get();
    if (recent.isNotEmpty) return recent;
    final last = (await dao.addedSummary().getSingle()).last;
    return [?last];
  }

  /// Re-plans and re-schedules; best-effort, like the other reminders.
  Future<void> sync() async {
    try {
      if (await _settings.read(SettingKey.dailyReminder) == 'false') {
        return await _reminders.syncNudges(const []);
      }
      final now = _now();
      var first = int.tryParse(await _settings.read(SettingKey.firstOpened));
      if (first == null || first == 0) {
        first = now.millisecondsSinceEpoch;
        await _settings.write(SettingKey.firstOpened, '$first');
      }
      await _reminders.syncNudges(
        planNudges(
          now: now,
          added: await _added(),
          firstOpened: DateTime.fromMillisecondsSinceEpoch(first),
          fixedMinute: int.tryParse(
            await _settings.read(SettingKey.dailyReminderTime),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Kharcha: daily reminder sync failed: $e');
    }
  }

  /// Re-plans whenever an entry is added, deleted or restored (and once
  /// now). The app holds this for its lifetime.
  StreamSubscription<void> follow() => _db.transactionsDao
      .addedSummary()
      .watchSingle()
      .distinct()
      .asyncMap((_) => sync())
      .listen(null);

  /// The phone's own notification permission dialog, once: on the first
  /// Home visit after the tour, or after the first entry saved, whichever
  /// comes first. Not when reminders are off or it's already allowed.
  /// Null when it didn't ask; else whether the user allowed them (Home
  /// then shows nothing else this launch).
  Future<bool?> askPermissionOnce() async {
    if (await _settings.read(SettingKey.notificationsAsked) == 'true') {
      return null;
    }
    if (await _settings.read(SettingKey.dailyReminder) == 'false') return null;
    try {
      if (await _reminders.notificationsAllowed()) return null;
      await _settings.write(SettingKey.notificationsAsked, 'true');
      return await _reminders.requestPermission();
    } catch (e) {
      debugPrint('Kharcha: notification permission failed: $e');
      return null;
    }
  }

  /// Settings' "notifications are off" line: the dialog again, or, when
  /// the phone won't show it any more, its settings for the app. Android
  /// doesn't say which; a "no" that comes back at once had no dialog
  /// (one the user answered takes longer), so only then the settings
  /// open, never right after the user said no. True once allowed.
  Future<bool> allowNotifications() async {
    try {
      final asked = Stopwatch()..start();
      if (await _reminders.requestPermission()) return true;
      if (asked.elapsed < noDialogWithin) {
        await _reminders.openNotificationSettings();
      }
    } catch (e) {
      debugPrint('Kharcha: notification permission failed: $e');
    }
    return false;
  }

  /// Faster than anyone can read and answer the dialog.
  static const noDialogWithin = Duration(milliseconds: 500);

  Future<bool> notificationsAllowed() async {
    try {
      return await _reminders.notificationsAllowed();
    } catch (_) {
      return true; // Unknown: don't nag.
    }
  }
}

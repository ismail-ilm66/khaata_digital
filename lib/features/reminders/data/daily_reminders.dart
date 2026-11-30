import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import '../domain/nudges.dart';

/// The Settings rows: on or off, the time picked (minutes of the day, null
/// = learned) and the time learned so far (null until there's enough).
typedef DailyReminderSettings = ({bool on, int? fixed, int? learned});

/// Reminders to add spending (DECISIONS #165): reads when entries were
/// saved, plans with [planNudges] and hands the plan to the notifications.
/// Runs again whenever entries change, the app comes back, a setting
/// changes, and in the background job.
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

  /// After the first entry saved on this phone: the notification
  /// permission, asked once (Android 13+ and iOS ask; older Android has
  /// it already).
  Future<void> askPermissionOnce() async {
    if (await _settings.read(SettingKey.notificationsAsked) == 'true') return;
    if (await _settings.read(SettingKey.dailyReminder) == 'false') return;
    await _settings.write(SettingKey.notificationsAsked, 'true');
    try {
      await _reminders.requestPermission();
    } catch (e) {
      debugPrint('Kharcha: notification permission failed: $e');
    }
  }
}

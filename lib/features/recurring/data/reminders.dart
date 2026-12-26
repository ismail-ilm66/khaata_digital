import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/latin_digits.dart';
import '../../../core/money/money_format.dart';
import '../../reminders/domain/nudges.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import '../../to_pay/domain/planned_payment.dart';
import '../../warranties/domain/warranty.dart';
import '../domain/recurring_rule.dart';

/// When a rule's bill reminder should fire: 9 am on the due day, or right
/// away (a minute from now) if that morning has already passed. Null when
/// there is nothing upcoming to remind about.
DateTime? reminderTimeFor(RecurringRule rule, DateTime now) {
  final due = rule.nextRunAt;
  if (!rule.remind || due == null || !due.isAfter(now)) return null;
  final morning = DateTime(due.year, due.month, due.day, 9);
  if (morning.isAfter(now)) return morning;
  final soon = now.add(const Duration(minutes: 1));
  return soon.isBefore(due) ? soon : due;
}

/// When a To pay item's reminder should fire: 9 am on its due day. Null
/// when it doesn't remind, or that morning has passed (it shows in red in
/// the app instead).
DateTime? toPayReminderTimeFor(PlannedPayment item, DateTime now) {
  final due = item.dueOn;
  if (!item.remind || item.isPaid || due == null) return null;
  final morning = DateTime(due.year, due.month, due.day, 9);
  return morning.isAfter(now) ? morning : null;
}

/// Stable notification id per rule.
int reminderIdFor(String ruleId) => ruleId.hashCode & 0x7fffffff;

/// Stable notification id per To pay item.
int toPayReminderIdFor(String itemId) => 'toPay:$itemId'.hashCode & 0x7fffffff;

/// Stable notification id per warranty reminder ([daysBefore] its end).
int warrantyReminderIdFor(String warrantyId, int daysBefore) =>
    'warranty:$warrantyId:$daysBefore'.hashCode & 0x7fffffff;

/// Stable notification id per reminder to add spending.
int nudgeReminderIdFor(int index) => 'nudge:$index'.hashCode & 0x7fffffff;

/// A reminder to add spending, in the app's language: the title and the
/// body. The wording takes turns ([Nudge.variant]); a lapsed one names the
/// last day something was added (its weekday within the week, else the
/// date).
(String, String) nudgeText(Nudge n, AppLocalizations l10n) {
  switch (n.kind) {
    case NudgeKind.first:
      return (l10n.nudgeFirstTitle, l10n.nudgeFirstBody);
    case NudgeKind.daily:
      return n.variant.isEven
          ? (l10n.nudgeDailyTitle, l10n.nudgeDailyBody)
          : (l10n.nudgeDailyTitle2, l10n.nudgeDailyBody2);
    case NudgeKind.lapsed:
      final since = n.since ?? n.at;
      final day = n.at.difference(since).inDays < 7
          ? DateFormat.EEEE(l10n.localeName).format(since)
          : DateFormat.MMMd(l10n.localeName).format(since);
      return switch (n.variant % 3) {
        0 => (l10n.nudgeLapsedTitle(day), l10n.nudgeLapsedBody),
        1 => (l10n.nudgeLapsedTitle2, l10n.nudgeLapsedBody2),
        _ => (l10n.nudgeLapsedTitle3, l10n.nudgeLapsedBody3),
      };
  }
}

/// Bill reminders (recurring rules and To pay) and reminders to add
/// spending, via local notifications — no server, no network.
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler(
    this._plugin,
    this._l10n, {
    DateTime Function()? now,
    DateTime? Function(RecurringRule rule, DateTime now)? timeFor,
    DateTime? Function(PlannedPayment item, DateTime now)? toPayTimeFor,
    @visibleForTesting Future<bool> Function()? ask,
  }) : _ask = ask,
       _now = now ?? DateTime.now,
       _timeFor = timeFor ?? reminderTimeFor,
       _toPayTimeFor = toPayTimeFor ?? toPayReminderTimeFor;

  final FlutterLocalNotificationsPlugin _plugin;

  /// Strings in the app's language (read from settings, so it also works
  /// in the background isolate).
  final Future<AppLocalizations> Function() _l10n;
  final DateTime Function() _now;

  /// When to fire for a rule; [reminderTimeFor] in the app. The on-device
  /// integration test swaps in "a few seconds from now".
  final DateTime? Function(RecurringRule rule, DateTime now) _timeFor;
  final DateTime? Function(PlannedPayment item, DateTime now) _toPayTimeFor;

  /// The platform's permission dialog; tests stand in for it.
  final Future<bool> Function()? _ask;

  /// The request Android is showing now. A second one meanwhile (a switch
  /// flipped twice, Home's one-time ask meeting the Repeat sheet's) waits
  /// for the same answer: Android refuses two at once (Crashlytics,
  /// "permissionRequestInProgress", DECISIONS #171).
  Future<bool>? _asking;

  static const _channel = AndroidNotificationDetails(
    'bill_reminders',
    'Bill reminders',
    channelDescription: 'Reminders for repeating bills and payments',
    importance: Importance.high,
    priority: Priority.high,
  );

  /// Quieter than bills: a nudge, not something due.
  static const _dailyChannel = AndroidNotificationDetails(
    'daily_reminders',
    'Reminders to add spending',
    channelDescription:
        'On days with nothing added, at the time you '
        'usually add things',
  );

  /// A person answered: as important as a bill, but its own switch.
  static const _replyChannel = AndroidNotificationDetails(
    'feedback_replies',
    'Replies from the Kharcha team',
    channelDescription: 'When the team answers a message you sent',
    importance: Importance.high,
    priority: Priority.high,
  );

  /// A warranty about to end: its own switch in the phone's settings.
  static const _warrantyChannel = AndroidNotificationDetails(
    'warranty_reminders',
    'Warranty reminders',
    channelDescription: '30 and 7 days before a warranty ends',
  );

  /// One notification for replies: a newer one replaces it.
  static const replyNotificationId = 900000;

  static bool _ready = false;

  /// Taps, buffered until the app listens (a tap can launch the app).
  static final StreamController<ReminderTap> _taps = StreamController();

  static void _tapped(String? payload) => _taps.add(ReminderTap.parse(payload));

  /// Plugin + timezone setup; safe to call more than once.
  static Future<void> init(FlutterLocalNotificationsPlugin plugin) async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } catch (_) {
      // Unknown zone name: fall back to UTC offsets (still correct times).
    }
    await plugin.initialize(
      settings: const InitializationSettings(
        // One colour: a full-colour icon shows as a blank disc.
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => _tapped(r.payload),
    );
    _ready = true;
    final launch = await plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tapped(launch!.notificationResponse?.payload);
    }
  }

  @override
  Stream<ReminderTap> get opened => _taps.stream;

  @override
  Future<bool> requestPermission() =>
      _asking ??= _request().whenComplete(() => _asking = null);

  /// Never throws: a refusal from the platform reads as "not allowed".
  Future<bool> _request() async {
    try {
      return await (_ask ?? _platformAsk)();
    } on PlatformException catch (e) {
      debugPrint('Kharcha: notification permission: ${e.code}');
      return false;
    }
  }

  Future<bool> _platformAsk() async {
    await init(_plugin);
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  @override
  Future<bool> notificationsAllowed() async {
    await init(_plugin);
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return ios?.isEnabled ?? false;
  }

  /// Android: the app's notification page (MainActivity); iOS: its page
  /// in Settings.
  static const _settings = MethodChannel('kharcha/settings');

  @override
  Future<void> openNotificationSettings() async {
    if (Platform.isAndroid) {
      await _settings.invokeMethod<void>('notifications');
    } else {
      await launchUrl(Uri.parse('app-settings:'));
    }
  }

  /// Cancels the scheduled reminders of [kind]. Ones from before To pay
  /// reminders existed carry no payload: those were recurring.
  Future<void> _cancel(ReminderKind kind) async {
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (ReminderTap.parse(p.payload).kind == kind) {
        await _plugin.cancel(id: p.id);
      }
    }
  }

  Future<void> _schedule(
    ReminderTap tap, {
    required int id,
    required DateTime at,
    required String title,
    required String body,
    AndroidNotificationDetails android = _channel,
  }) => _plugin.zonedSchedule(
    id: id,
    scheduledDate: tz.TZDateTime.from(at, tz.local),
    notificationDetails: NotificationDetails(
      android: android,
      iOS: const DarwinNotificationDetails(),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    title: title,
    body: body,
    payload: tap.payload,
  );

  @override
  Future<void> sync(List<RecurringRule> rules) async {
    await init(_plugin);
    await _cancel(ReminderKind.recurring);
    final l10n = await _l10n();
    final now = _now();
    for (final rule in rules) {
      final at = _timeFor(rule, now);
      if (at == null) continue;
      final t = rule.template;
      await _schedule(
        const ReminderTap(ReminderKind.recurring),
        id: reminderIdFor(rule.id),
        at: at,
        title: l10n.reminderTitle,
        body: l10n.reminderBody(
          t.note.isNotEmpty ? t.note : l10n.recurringEntry,
          const MoneyFormat().format(t.amount),
        ),
      );
    }
  }

  @override
  Future<void> syncToPay(List<PlannedPayment> open) async {
    await init(_plugin);
    await _cancel(ReminderKind.toPay);
    final l10n = await _l10n();
    final now = _now();
    for (final item in open) {
      final at = _toPayTimeFor(item, now);
      if (at == null) continue;
      await _schedule(
        const ReminderTap(ReminderKind.toPay),
        id: toPayReminderIdFor(item.id),
        at: at,
        title: l10n.toPayReminderTitle,
        body: l10n.reminderBody(
          item.title,
          const MoneyFormat().format(item.amount),
        ),
      );
    }
  }

  @override
  Future<void> showReply(String reply) async {
    await init(_plugin);
    final l10n = await _l10n();
    final body = reply.length > 140 ? '${reply.substring(0, 139)}…' : reply;
    await _plugin.show(
      id: replyNotificationId,
      title: l10n.teamReplied,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _replyChannel.channelId,
          _replyChannel.channelName,
          channelDescription: _replyChannel.channelDescription,
          importance: _replyChannel.importance,
          priority: _replyChannel.priority,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: const ReminderTap(ReminderKind.reply).payload,
    );
  }

  @override
  Future<void> syncWarranties(List<Warranty> warranties) async {
    await init(_plugin);
    await _cancel(ReminderKind.warranty);
    final l10n = await _l10n();
    // Month names, also in the background isolate.
    await initializeDateFormatting(l10n.localeName);
    final now = _now();
    for (final w in warranties) {
      final end = DateFormat.yMMMd(l10n.localeName).format(w.end.toLocal());
      for (final r in warrantyReminderTimes(w, now)) {
        await _schedule(
          ReminderTap(ReminderKind.warranty, id: w.id),
          id: warrantyReminderIdFor(w.id, r.daysBefore),
          at: r.at,
          title: l10n.warrantyReminderTitle(r.daysBefore),
          body: l10n.warrantyReminderBody(w.item, end),
          android: _warrantyChannel,
        );
      }
    }
  }

  @override
  Future<void> syncNudges(List<Nudge> nudges) async {
    await init(_plugin);
    await _cancel(ReminderKind.nudge);
    final l10n = await _l10n();
    // Weekday and month names, also in the background isolate.
    await initializeDateFormatting(l10n.localeName);
    for (final (i, n) in nudges.indexed) {
      final (title, body) = nudgeText(n, l10n);
      await _schedule(
        ReminderTap(ReminderKind.nudge, nudge: n.kind),
        id: nudgeReminderIdFor(i),
        at: n.at,
        title: title,
        body: body,
        android: _dailyChannel,
      );
    }
  }
}

@module
abstract class ReminderModule {
  @lazySingleton
  FlutterLocalNotificationsPlugin get notifications =>
      FlutterLocalNotificationsPlugin();

  /// Tests register a fake [ReminderScheduler] instead.
  @prod
  @lazySingleton
  ReminderScheduler reminders(
    FlutterLocalNotificationsPlugin plugin,
    SettingsRepository settings,
  ) => LocalReminderScheduler(plugin, () => reminderStrings(settings));
}

/// Reminder strings in the user's chosen app language (dates in 0–9, also
/// in the background isolate).
Future<AppLocalizations> reminderStrings(SettingsRepository settings) async {
  useLatinDigits();
  return lookupAppLocalizations(Locale(await settings.read(SettingKey.locale)));
}

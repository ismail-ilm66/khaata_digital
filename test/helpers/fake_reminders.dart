import 'dart:async';

import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/reminders/domain/nudges.dart';
import 'package:khaata_digital/features/to_pay/domain/planned_payment.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

/// Records reminder syncs instead of scheduling OS notifications.
class FakeReminderScheduler implements ReminderScheduler {
  final List<List<RecurringRule>> syncs = [];

  List<RecurringRule> get last => syncs.isEmpty ? const [] : syncs.last;

  int permissionRequests = 0;

  @override
  Future<void> sync(List<RecurringRule> rules) async => syncs.add(rules);

  /// Every To pay sync, newest last.
  final List<List<PlannedPayment>> toPaySyncs = [];

  @override
  Future<void> syncToPay(List<PlannedPayment> open) async =>
      toPaySyncs.add(open);

  /// Every sync of the reminders to add spending, newest last.
  final List<List<Nudge>> nudgeSyncs = [];

  @override
  Future<void> syncNudges(List<Nudge> nudges) async => nudgeSyncs.add(nudges);

  /// Add a kind here to "tap" a reminder.
  final taps = StreamController<ReminderTap>.broadcast();

  @override
  Stream<ReminderTap> get opened => taps.stream;

  /// What the phone says; [requestPermission] grants it unless
  /// [refuses].
  bool allowed = false;
  bool refuses = false;
  int settingsOpened = 0;

  /// The phone shows its dialog, and the user takes this long to answer
  /// (null: refused for good, no dialog, an instant "no").
  Duration? answersAfter;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (answersAfter case final wait?) await Future<void>.delayed(wait);
    if (!refuses) allowed = true;
    return allowed;
  }

  @override
  Future<bool> notificationsAllowed() async => allowed;

  @override
  Future<void> openNotificationSettings() async => settingsOpened++;

  /// Every warranty reminder sync, newest last.
  final List<List<Warranty>> warrantySyncs = [];

  @override
  Future<void> syncWarranties(List<Warranty> warranties) async =>
      warrantySyncs.add(warranties);

  /// Replies notified, newest last.
  final List<String> replies = [];

  @override
  Future<void> showReply(String reply) async => replies.add(reply);
}

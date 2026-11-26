import 'dart:async';

import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/to_pay/domain/planned_payment.dart';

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

  /// Add a kind here to "tap" a reminder.
  final taps = StreamController<ReminderKind>.broadcast();

  @override
  Stream<ReminderKind> get opened => taps.stream;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }
}

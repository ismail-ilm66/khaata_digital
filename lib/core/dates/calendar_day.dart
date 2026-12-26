import 'package:meta/meta.dart';

/// A date with no time of day, such as when something is due. Stored as
/// UTC midnight of that date, so it never moves when the phone's time zone
/// changes.
@immutable
class CalendarDay implements Comparable<CalendarDay> {
  const CalendarDay(this.year, this.month, this.day);

  /// The day [local] falls on, on this phone.
  factory CalendarDay.of(DateTime local) =>
      CalendarDay(local.year, local.month, local.day);

  factory CalendarDay.fromStorage(DateTime utc) =>
      CalendarDay(utc.year, utc.month, utc.day);

  final int year;
  final int month;
  final int day;

  DateTime toStorage() => DateTime.utc(year, month, day);

  /// Local midnight, for date pickers and labels.
  DateTime toLocal() => DateTime(year, month, day);

  bool isBefore(CalendarDay other) => compareTo(other) < 0;

  /// [months] later (earlier when negative), clamped to the last day of a
  /// shorter month: 31 Aug + 6 months is 28 Feb (29 in a leap year).
  CalendarDay addMonths(int months) {
    final index = year * 12 + (month - 1) + months;
    final y = index ~/ 12;
    final m = index % 12 + 1;
    final last = DateTime.utc(y, m + 1, 0).day;
    return CalendarDay(y, m, day <= last ? day : last);
  }

  /// [days] later (earlier when negative).
  CalendarDay addDays(int days) =>
      CalendarDay.fromStorage(DateTime.utc(year, month, day + days));

  /// Whole days from this day to [other]; negative when [other] is earlier.
  int daysUntil(CalendarDay other) =>
      other.toStorage().difference(toStorage()).inDays;

  /// Whole months from this day to [other] (0 when [other] isn't later):
  /// the largest n with `addMonths(n)` on or before [other].
  int monthsUntil(CalendarDay other) {
    if (!isBefore(other)) return 0;
    var n = (other.year - year) * 12 + other.month - month;
    while (n > 0 && other.isBefore(addMonths(n))) {
      n--;
    }
    return n;
  }

  @override
  int compareTo(CalendarDay other) => toStorage().compareTo(other.toStorage());

  @override
  bool operator ==(Object other) =>
      other is CalendarDay &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '$year-${'$month'.padLeft(2, '0')}-${'$day'.padLeft(2, '0')}';
}

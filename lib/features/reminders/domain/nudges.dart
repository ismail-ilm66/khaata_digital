import 'package:equatable/equatable.dart';

/// Reminders to add spending (DECISIONS #165), worked out on the phone
/// from when the user actually adds entries. Pure: tested without a
/// database or notifications.

/// What a reminder says.
enum NudgeKind {
  /// Nothing added yet: "Start with today".
  first,

  /// A day with nothing added yet: "Anything spent today?".
  daily,

  /// Nothing for 3+ days: "Nothing added since Monday".
  lapsed,
}

/// One scheduled reminder. [variant] picks one of the kind's wordings, so
/// repeats don't read the same; [since] is the day of the last entry
/// (lapsed reminders name it).
class Nudge extends Equatable {
  const Nudge(this.at, this.kind, {this.variant = 0, this.since});

  /// Local time.
  final DateTime at;
  final NudgeKind kind;
  final int variant;
  final DateTime? since;

  @override
  List<Object?> get props => [at, kind, variant, since];
}

/// Reminders come no earlier and no later than these (minutes of the day).
const int earliestMinute = 8 * 60;
const int latestMinute = 22 * 60;

/// Until the time is learned: 9 pm.
const int defaultMinute = 21 * 60;

/// How many reminders are scheduled ahead (about two months of "every few
/// days"); re-planned whenever the app opens or entries change.
const int maxNudges = 20;

/// Days with entries needed before the time is learned.
const int learnFromDays = 5;

/// Nothing added for this many days counts as drifting away; then a
/// reminder every [lapsedEvery] days, with no end (owner's choice).
const int lapsedAfter = 3;
const int lapsedEvery = 3;

/// Brand new (nothing added yet): days after first opening to remind on,
/// then every [lapsedEvery] days.
const List<int> firstDays = [0, 1, 3];

/// About an hour after the user usually finishes adding things, rounded
/// to the half hour, within [earliestMinute]–[latestMinute]. Null until
/// [learnFromDays] days have entries. [added] are when entries were saved
/// (local), any order.
int? learnedMinute(List<DateTime> added) {
  // Each day's last entry: when they're done for the day.
  final lastOfDay = <DateTime, int>{};
  for (final t in added) {
    final day = DateTime(t.year, t.month, t.day);
    final m = t.hour * 60 + t.minute;
    if ((lastOfDay[day] ?? -1) < m) lastOfDay[day] = m;
  }
  if (lastOfDay.length < learnFromDays) return null;
  final minutes = lastOfDay.values.toList()..sort();
  final median = minutes[minutes.length ~/ 2];
  final rounded = ((median + 60) / 30).round() * 30;
  return rounded.clamp(earliestMinute, latestMinute);
}

/// Weekdays ([DateTime.weekday]) the user never adds on, once there are
/// four weeks of history: no daily reminder those days. Lapsed reminders
/// still come.
Set<int> quietWeekdays(List<DateTime> added, DateTime now) {
  if (added.isEmpty) return const {};
  final first = added.reduce((a, b) => a.isBefore(b) ? a : b);
  if (now.difference(first).inDays < 28) return const {};
  final cutoff = now.subtract(const Duration(days: 56));
  final daysByWeekday = <int, Set<DateTime>>{};
  for (final t in added.where((t) => t.isAfter(cutoff))) {
    (daysByWeekday[t.weekday] ??= {}).add(DateTime(t.year, t.month, t.day));
  }
  // Only when the other days show a habit (two days or more each, on
  // average); otherwise every weekday is fair.
  final active = daysByWeekday.values.where((d) => d.length >= 2).length;
  if (active < 3) return const {};
  return {
    for (var w = DateTime.monday; w <= DateTime.sunday; w++)
      if ((daysByWeekday[w]?.length ?? 0) == 0) w,
  };
}

/// The reminders to schedule from [now] on.
///
/// - Never on a day something was added, never in the past.
/// - Nothing added yet: [firstDays] after [firstOpened], then every
///   [lapsedEvery] days ("Start with today").
/// - Otherwise the two days after the last entry get a daily reminder
///   (except [quietWeekdays]), then from [lapsedAfter] days every
///   [lapsedEvery] days a lapsed one naming that day.
/// - At [fixedMinute] if the user picked a time, else [learnedMinute],
///   else [defaultMinute].
List<Nudge> planNudges({
  required DateTime now,
  required List<DateTime> added,
  required DateTime firstOpened,
  int? fixedMinute,
}) {
  final minute = fixedMinute ?? learnedMinute(added) ?? defaultMinute;
  DateTime at(DateTime day) =>
      DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);
  DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
  DateTime plus(DateTime day, int n) =>
      DateTime(day.year, day.month, day.day + n);

  final out = <Nudge>[];
  void add(DateTime day, NudgeKind kind, int variant, {DateTime? since}) {
    final when = at(day);
    if (!when.isAfter(now) || out.length >= maxNudges) return;
    out.add(Nudge(when, kind, variant: variant, since: since));
  }

  /// Every [lapsedEvery] days from [from] days after [start], skipping
  /// those already past. The wording follows the step, so a day keeps its
  /// wording however often the plan is redone.
  void every(DateTime start, int from, NudgeKind kind, {DateTime? since}) {
    final behind = dayOf(now).difference(start).inDays - from;
    var step = behind > 0 ? behind ~/ lapsedEvery : 0;
    while (out.length < maxNudges) {
      add(plus(start, from + step * lapsedEvery), kind, step, since: since);
      step++;
    }
  }

  if (added.isEmpty) {
    final start = dayOf(firstOpened);
    for (final (i, d) in firstDays.indexed) {
      add(plus(start, d), NudgeKind.first, i);
    }
    every(start, firstDays.last + lapsedEvery, NudgeKind.first);
    return out;
  }

  final last = dayOf(added.reduce((a, b) => a.isAfter(b) ? a : b));
  final quiet = quietWeekdays(added, now);
  for (var d = 1; d < lapsedAfter; d++) {
    final day = plus(last, d);
    if (!quiet.contains(day.weekday)) add(day, NudgeKind.daily, d - 1);
  }
  every(last, lapsedAfter, NudgeKind.lapsed, since: last);
  return out;
}

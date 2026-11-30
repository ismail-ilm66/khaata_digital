import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/reminders/domain/nudges.dart';

/// Reminders to add spending, for every kind of user (DECISIONS #165).
void main() {
  // Monday 30 November 2026, 10 am.
  final now = DateTime(2026, 11, 30, 10);
  DateTime day(int d, [int h = 20, int m = 0]) =>
      DateTime(2026, 11, 30 + d, h, m);

  List<DateTime> times(List<Nudge> n) => [for (final x in n) x.at];

  group('the time', () {
    test('9 pm until five days have entries', () {
      expect(learnedMinute([for (var d = 0; d < 4; d++) day(-d)]), isNull);
    });

    test('an hour after they usually finish, to the half hour', () {
      // Last entry of each day around 8:10 pm.
      final added = [
        for (var d = 1; d <= 6; d++) ...[day(-d, 9), day(-d, 20, 10)],
      ];
      expect(learnedMinute(added), 21 * 60 + 0); // 21:10 → 21:00
    });

    test('never before 8 am or after 10 pm', () {
      expect(
        learnedMinute([for (var d = 1; d <= 6; d++) day(-d, 23, 30)]),
        latestMinute,
      );
      expect(
        learnedMinute([for (var d = 1; d <= 6; d++) day(-d, 5)]),
        earliestMinute,
      );
    });
  });

  group('brand new: nothing added yet', () {
    test('day 1, 2 and 4, then every 3 days', () {
      final plan = planNudges(now: now, added: const [], firstOpened: now);
      expect(plan.every((n) => n.kind == NudgeKind.first), isTrue);
      expect(times(plan).take(5), [
        day(0, 21),
        day(1, 21),
        day(3, 21),
        day(6, 21),
        day(9, 21),
      ]);
      expect(plan, hasLength(maxNudges));
    });

    test('opened long ago: the next ones, not months of past days', () {
      final plan = planNudges(
        now: now,
        added: const [],
        firstOpened: now.subtract(const Duration(days: 400)),
      );
      expect(plan, hasLength(maxNudges));
      expect(plan.first.at.isAfter(now), isTrue);
      expect(plan.first.at.difference(now).inDays, lessThan(lapsedEvery));
    });
  });

  group('has entries', () {
    test('added today: nothing today; tomorrow and the day after, then '
        'drifting every 3 days', () {
      final plan = planNudges(
        now: now,
        added: [day(0, 9)],
        firstOpened: day(-2),
      );
      expect(plan.map((n) => (n.at, n.kind)).take(4), [
        (day(1, 21), NudgeKind.daily),
        (day(2, 21), NudgeKind.daily),
        (day(3, 21), NudgeKind.lapsed),
        (day(6, 21), NudgeKind.lapsed),
      ]);
      expect(plan[2].since, DateTime(2026, 11, 30));
    });

    test('nothing yet today: tonight', () {
      final plan = planNudges(now: now, added: [day(-1)], firstOpened: day(-9));
      expect(plan.first.at, day(0, 21));
      expect(plan.first.kind, NudgeKind.daily);
    });

    test('a time they picked wins over the learned one', () {
      final plan = planNudges(
        now: now,
        added: [day(-1)],
        firstOpened: day(-9),
        fixedMinute: 19 * 60 + 15,
      );
      expect(plan.first.at, day(0, 19, 15));
    });

    test('past the time today: tomorrow, never in the past', () {
      final late = DateTime(2026, 11, 30, 22, 30);
      final plan = planNudges(
        now: late,
        added: [day(-1)],
        firstOpened: day(-9),
      );
      expect(plan.every((n) => n.at.isAfter(late)), isTrue);
      expect(plan.first.at, day(1, 21));
    });

    test('away for weeks: every 3 days, with no end', () {
      final last = now.subtract(const Duration(days: 40));
      final plan = planNudges(now: now, added: [last], firstOpened: last);
      expect(plan.every((n) => n.kind == NudgeKind.lapsed), isTrue);
      expect(plan, hasLength(maxNudges));
      final gaps = [
        for (var i = 1; i < plan.length; i++)
          plan[i].at.difference(plan[i - 1].at).inDays,
      ];
      expect(gaps.toSet(), {lapsedEvery});
    });

    test('the wording of a day stays put when re-planned', () {
      final last = day(-1);
      final a = planNudges(now: now, added: [last], firstOpened: last);
      final b = planNudges(
        now: now.add(const Duration(days: 3)),
        added: [last],
        firstOpened: last,
      );
      final same = b.first;
      expect(a.firstWhere((n) => n.at == same.at).variant, same.variant);
    });
  });

  test('a weekday they never use gets no daily reminder', () {
    // Eight weeks of entries on every day but Tuesday.
    final added = [
      for (var d = 1; d <= 56; d++)
        if (now.subtract(Duration(days: d)).weekday != DateTime.tuesday)
          now.subtract(Duration(days: d)),
    ];
    expect(quietWeekdays(added, now), {DateTime.tuesday});
    final plan = planNudges(
      now: now,
      added: [...added, day(0, 9)],
      firstOpened: day(-60),
    );
    // Monday entry: Tuesday (day 1) skipped, Wednesday reminded.
    expect(plan.first.at.weekday, DateTime.wednesday);
    expect(plan.first.kind, NudgeKind.daily);
  });
}

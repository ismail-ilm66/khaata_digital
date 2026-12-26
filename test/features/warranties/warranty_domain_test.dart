import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

/// Warranties: when they end, how they're grouped and what the pill says,
/// and when they remind (DECISIONS #202).
void main() {
  Warranty w({
    String id = 'w1',
    String item = 'Fridge',
    CalendarDay start = const CalendarDay(2026, 12, 25),
    CalendarDay? end,
    int? months = 12,
  }) => Warranty(
    id: id,
    item: item,
    start: start,
    end: end ?? start.addMonths(months!),
    months: months,
  );

  group('calendar arithmetic', () {
    test('adding months keeps the day, clamped at a month end', () {
      const d = CalendarDay(2026, 12, 25);
      expect(d.addMonths(12), const CalendarDay(2027, 12, 25));
      expect(d.addMonths(6), const CalendarDay(2027, 6, 25));
      expect(d.addMonths(-12), const CalendarDay(2025, 12, 25));
      expect(
        const CalendarDay(2026, 8, 31).addMonths(6),
        const CalendarDay(2027, 2, 28),
      );
      expect(
        const CalendarDay(2027, 8, 31).addMonths(6),
        const CalendarDay(2028, 2, 29),
        reason: 'leap year',
      );
    });

    test('days and whole months between days', () {
      const a = CalendarDay(2026, 12, 25);
      expect(a.addDays(7), const CalendarDay(2027, 1, 1));
      expect(a.addDays(-30), const CalendarDay(2026, 11, 25));
      expect(a.daysUntil(const CalendarDay(2027, 1, 1)), 7);
      expect(a.daysUntil(const CalendarDay(2026, 12, 20)), -5);
      expect(a.monthsUntil(const CalendarDay(2027, 12, 25)), 12);
      expect(a.monthsUntil(const CalendarDay(2027, 12, 24)), 11);
      expect(a.monthsUntil(const CalendarDay(2026, 12, 1)), 0);
      expect(
        const CalendarDay(
          2026,
          8,
          31,
        ).monthsUntil(const CalendarDay(2027, 2, 28)),
        6,
      );
    });
  });

  group('the end date', () {
    test('a length counts from the day it was bought', () {
      final d = WarrantyDraft(
        item: 'Fridge',
        start: const CalendarDay(2026, 12, 25),
        months: 12,
      );
      expect(d.end, const CalendarDay(2027, 12, 25));
      expect(
        d.startingOn(const CalendarDay(2026, 1, 31)).end,
        const CalendarDay(2027, 1, 31),
      );
    });

    test('a picked end date stays as picked', () {
      final d = WarrantyDraft(
        item: 'Phone',
        start: const CalendarDay(2026, 12, 25),
        pickedEnd: const CalendarDay(2027, 3, 1),
      );
      expect(d.end, const CalendarDay(2027, 3, 1));
      expect(d.withItem('Tablet').item, 'Tablet');
      final priced = d.withPrice(Money.major(500, Currency.pkr));
      expect(priced.price, Money.major(500, Currency.pkr));
      expect(priced.end, d.end);
    });

    test('a warranty back to a draft keeps its choice', () {
      final picked = w(end: const CalendarDay(2027, 3, 1), months: null);
      expect(picked.toDraft().pickedEnd, const CalendarDay(2027, 3, 1));
      expect(picked.toDraft().months, isNull);
      expect(w().toDraft().months, 12);
      expect(w().toDraft().end, const CalendarDay(2027, 12, 25));
    });

    test('its length: the one chosen, or the whole months picked', () {
      expect(w(months: 24).lengthMonths, 24);
      expect(
        w(end: const CalendarDay(2027, 6, 30), months: null).lengthMonths,
        6,
      );
      expect(
        w(end: const CalendarDay(2027, 1, 10), months: null).lengthMonths,
        isNull,
        reason: 'under a month',
      );
      expect(splitMonths(18), (years: 1, months: 6));
    });
  });

  group('status and grouping', () {
    const today = CalendarDay(2026, 12, 25);

    test('ending soon within 30 days, covered on its last day', () {
      final soon = w(start: const CalendarDay(2025, 12, 25));
      expect(soon.daysLeft(today), 0);
      expect(soon.statusOn(today), WarrantyStatus.endingSoon);
      expect(
        w(end: today.addDays(30), months: null).statusOn(today),
        WarrantyStatus.endingSoon,
      );
      expect(
        w(end: today.addDays(31), months: null).statusOn(today),
        WarrantyStatus.active,
      );
      expect(
        w(end: today.addDays(-1), months: null).statusOn(today),
        WarrantyStatus.ended,
      );
    });

    test('time left in whole months, at least one while active', () {
      expect(w().monthsLeft(today), 12);
      expect(w().monthsLeft(today.addDays(40)), 10);
      expect(w(end: today.addDays(31), months: null).monthsLeft(today), 1);
    });

    test('three groups, soonest first; ended ones most recent first', () {
      final groups = WarrantyGroups.of([
        w(id: 'a', item: 'TV', end: today.addDays(300), months: null),
        w(id: 'b', item: 'AC', end: today.addDays(10), months: null),
        w(id: 'c', item: 'Old', end: today.addDays(-100), months: null),
        w(id: 'd', item: 'Iron', end: today.addDays(3), months: null),
        w(id: 'e', item: 'Fan', end: today.addDays(-2), months: null),
        w(id: 'f', item: 'Phone', end: today.addDays(90), months: null),
      ], today);
      expect(groups.endingSoon.map((x) => x.item), ['Iron', 'AC']);
      expect(groups.active.map((x) => x.item), ['Phone', 'TV']);
      expect(groups.ended.map((x) => x.item), ['Fan', 'Old']);
      expect(groups.isEmpty, isFalse);
      expect(WarrantyGroups.of(const [], today).isEmpty, isTrue);
    });
  });

  group('reminders', () {
    test('30 and 7 days before the end, at 9 am', () {
      final times = warrantyReminderTimes(w(), DateTime(2026, 12, 25, 14));
      expect(times, [
        (at: DateTime(2027, 11, 25, 9), daysBefore: 30),
        (at: DateTime(2027, 12, 18, 9), daysBefore: 7),
      ]);
    });

    test('only those still ahead', () {
      final ends = w(end: const CalendarDay(2027, 1, 10), months: null);
      expect(warrantyReminderTimes(ends, DateTime(2026, 12, 25, 14)), [
        (at: DateTime(2027, 1, 3, 9), daysBefore: 7),
      ]);
      expect(warrantyReminderTimes(ends, DateTime(2027, 1, 3, 9)), isEmpty);
    });

    test('a tap opens that warranty', () {
      const tap = ReminderTap(ReminderKind.warranty, id: 'abc-1');
      expect(tap.payload, 'warranty:abc-1');
      final back = ReminderTap.parse(tap.payload);
      expect(back.kind, ReminderKind.warranty);
      expect(back.id, 'abc-1');
      expect(back.nudge, isNull);
      expect(ReminderTap.parse('warranty').id, isNull);
      expect(ReminderTap.parse('toPay').id, isNull);
    });
  });
}

import 'package:equatable/equatable.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/money/money.dart';
import '../../transactions/domain/ledger_entry.dart';

/// The lengths offered as one-tap choices, in months.
const List<int> warrantyLengths = [6, 12, 24, 36];

/// Left at most this many days: "Ending soon", and the first reminder.
const int warrantyEndingSoonDays = 30;

/// Reminders go out this many days before a warranty ends.
const List<int> warrantyReminderDays = [30, 7];

/// Where a warranty stands against today. It still covers the item on its
/// last day.
enum WarrantyStatus { endingSoon, active, ended }

/// How long a warranty runs (or has left), in whole years and months:
/// 18 months is (1, 6).
({int years, int months}) splitMonths(int months) =>
    (years: months ~/ 12, months: months % 12);

/// A warranty on something bought: what it is, from when to when, and the
/// slip and card. Linked to the expense that bought it ([transactionId]),
/// whose receipts are then its [photos]; on its own, its photos are its
/// own (DECISIONS #202).
class Warranty extends Equatable {
  const Warranty({
    required this.id,
    required this.item,
    required this.start,
    required this.end,
    this.shop,
    this.months,
    this.price,
    this.transactionId,
    this.note = '',
    this.photos = const [],
  });

  final String id;
  final String item;
  final String? shop;

  /// The day it was bought: the expense's day when linked.
  final CalendarDay start;

  /// Its last covered day.
  final CalendarDay end;

  /// The length chosen (6, 12, 24, 36…); null when an end date was picked.
  final int? months;
  final Money? price;
  final String? transactionId;
  final String note;

  /// The expense's receipts when linked, else the warranty's own photos.
  final List<Attachment> photos;

  bool get isLinked => transactionId != null;

  /// Days from [today] to [end]: 0 on the last day, negative once ended.
  int daysLeft(CalendarDay today) => today.daysUntil(end);

  WarrantyStatus statusOn(CalendarDay today) {
    final left = daysLeft(today);
    if (left < 0) return WarrantyStatus.ended;
    return left <= warrantyEndingSoonDays
        ? WarrantyStatus.endingSoon
        : WarrantyStatus.active;
  }

  /// Whole months left from [today]; at least 1 while active.
  int monthsLeft(CalendarDay today) {
    final n = today.monthsUntil(end);
    return n < 1 && daysLeft(today) > 0 ? 1 : n;
  }

  /// The length to show: the one chosen, else how many whole months the
  /// picked dates span (null under a month).
  int? get lengthMonths {
    if (months != null) return months;
    final n = start.monthsUntil(end);
    return n == 0 ? null : n;
  }

  WarrantyDraft toDraft() => WarrantyDraft(
    item: item,
    shop: shop,
    start: start,
    months: months,
    pickedEnd: months == null ? end : null,
    price: price,
    note: note,
    keptPhotos: isLinked ? const [] : photos,
  );

  @override
  List<Object?> get props => [
    id,
    item,
    shop,
    start,
    end,
    months,
    price,
    transactionId,
    note,
    photos,
  ];
}

/// What the warranty forms produce. The end is [months] after [start], or
/// [pickedEnd] when no length was chosen.
class WarrantyDraft extends Equatable {
  const WarrantyDraft({
    required this.item,
    required this.start,
    this.months,
    this.pickedEnd,
    this.shop,
    this.price,
    this.note = '',
    this.keptPhotos = const [],
    this.newPhotoPaths = const [],
  }) : assert(months != null || pickedEnd != null, 'needs a length or an end');

  final String item;
  final String? shop;
  final CalendarDay start;
  final int? months;
  final CalendarDay? pickedEnd;
  final Money? price;
  final String note;

  /// Own photos already stored that stay (standalone warranties).
  final List<Attachment> keptPhotos;

  /// Own photos just picked, still to be stored.
  final List<String> newPhotoPaths;

  CalendarDay get end => months != null ? start.addMonths(months!) : pickedEnd!;

  /// The same warranty starting on [day] (the expense's date moved).
  WarrantyDraft startingOn(CalendarDay day) => WarrantyDraft(
    item: item,
    shop: shop,
    start: day,
    months: months,
    pickedEnd: pickedEnd,
    price: price,
    note: note,
    keptPhotos: keptPhotos,
    newPhotoPaths: newPhotoPaths,
  );

  WarrantyDraft withItem(String item) => WarrantyDraft(
    item: item,
    shop: shop,
    start: start,
    months: months,
    pickedEnd: pickedEnd,
    price: price,
    note: note,
    keptPhotos: keptPhotos,
    newPhotoPaths: newPhotoPaths,
  );

  WarrantyDraft withPrice(Money? price) => WarrantyDraft(
    item: item,
    shop: shop,
    start: start,
    months: months,
    pickedEnd: pickedEnd,
    price: price,
    note: note,
    keptPhotos: keptPhotos,
    newPhotoPaths: newPhotoPaths,
  );

  @override
  List<Object?> get props => [
    item,
    shop,
    start,
    months,
    pickedEnd,
    price,
    note,
    keptPhotos,
    newPhotoPaths,
  ];
}

/// The list's three groups, each in order of end date (soonest first;
/// ended ones most recent first).
class WarrantyGroups extends Equatable {
  const WarrantyGroups({
    required this.endingSoon,
    required this.active,
    required this.ended,
  });

  factory WarrantyGroups.of(Iterable<Warranty> all, CalendarDay today) {
    final soon = <Warranty>[];
    final active = <Warranty>[];
    final ended = <Warranty>[];
    for (final w in all) {
      switch (w.statusOn(today)) {
        case WarrantyStatus.endingSoon:
          soon.add(w);
        case WarrantyStatus.active:
          active.add(w);
        case WarrantyStatus.ended:
          ended.add(w);
      }
    }
    int byEnd(Warranty a, Warranty b) => a.end.compareTo(b.end);
    return WarrantyGroups(
      endingSoon: soon..sort(byEnd),
      active: active..sort(byEnd),
      ended: ended..sort((a, b) => byEnd(b, a)),
    );
  }

  final List<Warranty> endingSoon;
  final List<Warranty> active;
  final List<Warranty> ended;

  bool get isEmpty => endingSoon.isEmpty && active.isEmpty && ended.isEmpty;

  @override
  List<Object?> get props => [endingSoon, active, ended];
}

/// A warranty reminder: when, and how many days before the end.
typedef WarrantyReminder = ({DateTime at, int daysBefore});

/// When [w]'s reminders fire: [warrantyReminderDays] before its end, at
/// [hour] local time (9 am, like To pay). Only those still ahead of [now].
List<WarrantyReminder> warrantyReminderTimes(
  Warranty w,
  DateTime now, {
  int hour = 9,
}) => [
  for (final days in warrantyReminderDays)
    if (w.end.addDays(-days) case final day
        when DateTime(day.year, day.month, day.day, hour).isAfter(now))
      (at: DateTime(day.year, day.month, day.day, hour), daysBefore: days),
];

abstract interface class WarrantiesRepository {
  /// Every warranty, soonest end first. One on a deleted expense is
  /// hidden (it comes back if the delete is undone).
  Stream<List<Warranty>> watchAll();

  Stream<Warranty?> watchOne(String id);

  /// The warranty on expense [transactionId], if any.
  Future<Warranty?> forTransaction(String transactionId);

  /// A warranty on its own (bought before Kharcha). Returns its id.
  Future<String> add(WarrantyDraft draft);

  /// Changes one; for a standalone one, also its photos.
  Future<void> update(String id, WarrantyDraft draft);

  /// Deletes it and its own photos.
  Future<void> remove(String id);

  /// Puts [draft] on expense [transactionId], replacing the one it has;
  /// null takes it off. Returns the warranty's id, if any.
  Future<String?> saveForTransaction(
    String transactionId,
    WarrantyDraft? draft,
  );
}

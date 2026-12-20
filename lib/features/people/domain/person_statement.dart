import 'package:equatable/equatable.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import 'person.dart';

/// A person's ledger over a period, oldest first, as the shared PDF shows
/// it: one [StatementSection] per currency with anything to show.
class PersonStatement extends Equatable {
  const PersonStatement({
    required this.person,
    required this.range,
    required this.sections,
  });

  /// [newestFirst] is [PeopleRepository.watchLedger]'s list; [range] null
  /// means all time. [primary] (the home currency) comes first.
  factory PersonStatement.of(
    Person person,
    List<LedgerLine> newestFirst, {
    DateRange? range,
    Currency? primary,
  }) {
    final byCurrency = <Currency, List<LedgerLine>>{};
    for (final line in newestFirst.reversed) {
      byCurrency.putIfAbsent(line.delta.currency, () => []).add(line);
    }
    final currencies = [
      if (byCurrency.containsKey(primary)) primary!,
      ...byCurrency.keys.where((c) => c != primary),
    ];
    return PersonStatement(
      person: person,
      range: range,
      sections: [
        for (final c in currencies)
          ?StatementSection._of(c, byCurrency[c]!, range),
      ],
    );
  }

  final Person person;
  final DateRange? range;
  final List<StatementSection> sections;

  int get rowCount => sections.fold(0, (n, s) => n + s.rows.length);

  /// The first and last day the statement covers: the period, or for all
  /// time the oldest row (or starting balance) through [today].
  (DateTime, DateTime)? span(DateTime today) {
    if (range case final r?) {
      final day = DateTime(today.year, today.month, today.day);
      return (r.start, r.lastDay.isAfter(day) ? day : r.lastDay);
    }
    final firsts = [
      for (final s in sections) ?s.rows.firstOrNull?.occurredAt,
      if (person.opening != null) ?person.addedAt,
    ];
    if (firsts.isEmpty) return null;
    final first = firsts.reduce((a, b) => a.isBefore(b) ? a : b).toLocal();
    return (DateTime(first.year, first.month, first.day), today);
  }

  @override
  List<Object?> get props => [person, range, sections];
}

/// One currency's part of a [PersonStatement]. Balances are signed like
/// [LedgerLine.runningBalance]: + they owe me.
class StatementSection extends Equatable {
  const StatementSection({
    required this.currency,
    required this.broughtForward,
    required this.rows,
  });

  /// [oldestFirst] lines in [currency]. The starting balance always folds
  /// into [broughtForward], as does everything before [range].
  static StatementSection? _of(
    Currency currency,
    List<LedgerLine> oldestFirst,
    DateRange? range,
  ) {
    var forward = Money.zero(currency);
    final rows = <LedgerLine>[];
    for (final line in oldestFirst) {
      final at = line.occurredAt.toLocal();
      if (line.opening != null || (range != null && at.isBefore(range.start))) {
        forward = line.runningBalance;
      } else if (range == null || at.isBefore(range.end)) {
        rows.add(line);
      }
    }
    if (rows.isEmpty && forward.isZero) return null;
    return StatementSection(
      currency: currency,
      broughtForward: forward,
      rows: rows,
    );
  }

  final Currency currency;
  final Money broughtForward;

  /// Entries and write-offs in the period, oldest first.
  final List<LedgerLine> rows;

  Money _sum(bool Function(LedgerLine) test) => rows
      .where(test)
      .fold(Money.zero(currency), (sum, x) => sum + x.delta.abs());

  /// Money given to them (entries only).
  Money get given => _sum((x) => x.writeOff == null && x.delta.isPositive);

  /// Money received from them (entries only).
  Money get received => _sum((x) => x.writeOff == null && x.delta.isNegative);

  /// What I let go of what they owed me.
  Money get writtenOff =>
      _sum((x) => x.writeOff != null && !x.writeOff!.isForgiven);

  /// What they let go of what I owed them.
  Money get forgiven =>
      _sum((x) => x.writeOff != null && x.writeOff!.isForgiven);

  Money get closing => rows.isEmpty ? broughtForward : rows.last.runningBalance;

  @override
  List<Object?> get props => [currency, broughtForward, rows];
}

import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import '../../transactions/domain/transaction_type.dart';

/// One transaction in file-exchange form: names instead of ids, local
/// date-time to the minute. What exports write and imports read.
class ExchangeRecord extends Equatable {
  const ExchangeRecord({
    required this.type,
    required this.at,
    required this.amount,
    required this.account,
    this.id,
    this.toAccount,
    this.toAmount,
    this.fxRateMicros,
    this.category,
    this.person,
    this.note = '',
    this.place,
    this.tags = const [],
    this.events = const [],
  });

  /// Kharcha entry id, when the file came from Kharcha.
  final String? id;
  final TransactionType type;

  /// Local, minute precision.
  final DateTime at;

  /// Positive, except adjustments (signed).
  final Money amount;
  final String account;
  final String? toAccount;

  /// Transfers: what the destination received (its currency).
  final Money? toAmount;
  final int? fxRateMicros;
  final String? category;

  /// Udhaar: the person (expense = I gave, income = I received).
  final String? person;
  final String note;
  final String? place;
  final List<String> tags;
  final List<String> events;

  @override
  List<Object?> get props => [
    id,
    type,
    at,
    amount,
    account,
    toAccount,
    toAmount,
    fxRateMicros,
    category,
    person,
    note,
    place,
    tags,
    events,
  ];

  /// The same record with every name (accounts, category, person, tags,
  /// events) passed through [f].
  ExchangeRecord mapNames(String Function(String) f) => ExchangeRecord(
    id: id,
    type: type,
    at: at,
    amount: amount,
    account: f(account),
    toAccount: toAccount == null ? null : f(toAccount!),
    toAmount: toAmount,
    fxRateMicros: fxRateMicros,
    category: category == null ? null : f(category!),
    person: person == null ? null : f(person!),
    note: note,
    place: place,
    tags: [for (final t in tags) f(t)],
    events: [for (final e in events) f(e)],
  );

  @override
  String toString() =>
      'ExchangeRecord($type $at $amount $account→$toAccount '
      'cat=$category person=$person note=$note)';
}

/// A non-fatal problem found while reading a file, by 1-based row number.
class ExchangeWarning extends Equatable {
  const ExchangeWarning(this.row, this.kind, [this.detail = '']);

  final int row;
  final ExchangeWarningKind kind;
  final String detail;

  @override
  List<Object?> get props => [row, kind, detail];
}

enum ExchangeWarningKind {
  /// A transfer row with no partner; kept as an adjustment.
  unpairedTransfer,

  /// A row that couldn't be read (bad date or amount); skipped.
  unreadableRow,

  /// A row for an amount of 0; skipped, as it moves no money.
  zeroAmount,

  /// A row with no account name; kept in the account named in the detail.
  noAccount,

  /// A Hysab Kytab row with a blank date (#209); kept on the day of the
  /// row above, with the tag named in the detail.
  noDate,
}

class ExchangeResult extends Equatable {
  const ExchangeResult(this.records, this.warnings, {this.lines = const []});

  final List<ExchangeRecord> records;
  final List<ExchangeWarning> warnings;

  /// For each record, the 1-based file rows it was read from (two for a
  /// paired transfer). Used to fingerprint records for idempotent import.
  final List<List<int>> lines;

  @override
  List<Object?> get props => [records, warnings];
}

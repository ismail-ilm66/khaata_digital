import 'package:equatable/equatable.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import 'entry_query.dart';
import 'ledger_entry.dart';

/// One page of results; [hasMore] when the query's limit cut it short.
/// Pages always end on a whole day so daily totals are never partial.
class EntryPage extends Equatable {
  const EntryPage(this.items, {required this.hasMore});

  static const empty = EntryPage([], hasMore: false);

  final List<EntryView> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}

/// Income and expense per currency over a range.
class PeriodTotals extends Equatable {
  const PeriodTotals({required this.income, required this.expense});

  static const empty = PeriodTotals(income: {}, expense: {});

  final Map<Currency, Money> income;
  final Map<Currency, Money> expense;

  Money incomeIn(Currency c) => income[c] ?? Money.zero(c);
  Money expenseIn(Currency c) => expense[c] ?? Money.zero(c);

  @override
  List<Object?> get props => [income, expense];
}

/// What a filtered list adds up to: every entry counted, and income and
/// spending per currency (udhaar counted but not summed, as everywhere).
class EntrySummary extends Equatable {
  const EntrySummary({required this.count, required this.totals});

  static const empty = EntrySummary(count: 0, totals: PeriodTotals.empty);

  final int count;
  final PeriodTotals totals;

  @override
  List<Object?> get props => [count, totals];
}

abstract interface class TransactionsRepository {
  Stream<EntryPage> watch(EntryQuery query);
  Stream<EntryView?> watchOne(String id);
  Future<LedgerEntry?> byId(String id);

  /// Creates (no [id]) or replaces the entry. Throws [ValidationFailure]
  /// or [StorageFailure]. Returns the entry id.
  Future<String> save(EntryDraft draft, {String? id});

  /// Creates every draft, all or none (a split bill). Returns the ids in
  /// the same order.
  Future<List<String>> saveAll(List<EntryDraft> drafts);

  /// Saves one entry split across categories (DECISIONS #159): each part
  /// is `(id, draft)`, id null for a new part. With [group] (an existing
  /// split) parts left out are deleted. A single part is saved as a plain
  /// entry. All or none; returns the parts' ids in order.
  Future<List<String>> saveSplit(
    List<({String? id, EntryDraft draft})> parts, {
    String? group,
  });

  /// Saves a copy of entry [id] on [at], without its receipts: the whole
  /// split, or both sides of a transfer between people, as a new one
  /// (#215). Returns the copy's id (its first part's), null if [id] is
  /// gone.
  Future<String?> duplicate(String id, DateTime at);

  /// The live parts of a split, in order.
  Future<List<LedgerEntry>> splitParts(String group);
  Stream<List<EntryView>> watchSplit(String group);

  /// Soft delete (a split's part takes the whole split); reversible with
  /// [restore].
  Future<void> delete(String id);
  Future<void> restore(String id);

  Stream<PeriodTotals> watchTotals(DateRange range);

  /// [watch]'s matches for [query], counted and added up (no paging).
  Stream<EntrySummary> watchSummary(EntryQuery query);

  /// When the first and the last entry happened; null with none.
  Stream<({DateTime first, DateTime last})?> watchSpan();

  /// Every tag name in use, alphabetical.
  Future<List<String>> tagNames();

  /// Category ids by how often live entries use them, most used first.
  Future<List<String>> frequentCategoryIds({int limit = 8});

  /// Account ids by how often live entries use them, most used first.
  Future<List<String>> frequentAccountIds();

  /// [frequentAccountIds], kept up to date as entries change.
  Stream<List<String>> watchFrequentAccountIds();

  /// Absolute path of a stored receipt image.
  Future<String> receiptPath(Attachment attachment);
}

import 'package:equatable/equatable.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../accounts/domain/account.dart';
import '../../categories/domain/category.dart';
import 'transaction_type.dart';

/// A stored receipt image.
class Attachment extends Equatable {
  const Attachment({
    required this.id,
    required this.fileName,
    required this.mime,
    required this.byteSize,
    required this.sha256,
  });

  final String id;
  final String fileName;
  final String mime;
  final int byteSize;
  final String sha256;

  @override
  List<Object?> get props => [id, fileName, mime, byteSize, sha256];
}

/// A stored transaction. Transfers are one entry moving money from
/// [accountId] to [toAccountId].
class LedgerEntry extends Equatable {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.accountId,
    required this.occurredAt,
    this.toAccountId,
    this.toAmount,
    this.fxRateMicros,
    this.categoryId,
    this.personId,
    this.note = '',
    this.place,
    this.tags = const [],
    this.events = const [],
    this.attachments = const [],
    this.splitGroup,
  });

  final String id;
  final TransactionType type;

  /// Always positive except for adjustments (signed).
  final Money amount;
  final String accountId;
  final String? toAccountId;

  /// Cross-currency transfers: amount credited, in the destination currency.
  final Money? toAmount;
  final int? fxRateMicros;
  final String? categoryId;
  final String? personId;

  /// UTC.
  final DateTime occurredAt;
  final String note;
  final String? place;
  final List<String> tags;

  /// Hysab Kytab-style event labels (e.g. "Eid 2026").
  final List<String> events;
  final List<Attachment> attachments;

  /// Set on each part of one entry split across categories (#159).
  final String? splitGroup;

  /// The amount as it affects "my money": expenses negative, income
  /// positive, adjustments as stored, transfers unsigned (they net to zero).
  Money get signedAmount => switch (type) {
    TransactionType.expense => -amount,
    _ => amount,
  };

  /// What this entry did to [accountId]'s balance, in that account's
  /// currency: a transfer is − from its source and + into its destination.
  Money effectOn(String accountId) => accountId == toAccountId
      ? toAmount ?? amount
      : switch (type) {
          TransactionType.expense || TransactionType.transfer => -amount,
          _ => amount,
        };

  /// Pre-fills an edit with exactly the stored values — the date included
  /// (spec complaint #7: editing must never reset the date).
  EntryDraft toDraft() => EntryDraft(
    type: type,
    amount: amount.abs(),
    accountId: accountId,
    toAccountId: toAccountId,
    toAmount: toAmount,
    fxRateMicros: fxRateMicros,
    categoryId: categoryId,
    personId: personId,
    occurredAt: occurredAt,
    note: note,
    place: place,
    tags: tags,
    events: events,
    keptAttachments: attachments,
    splitGroup: splitGroup,
  );

  /// A new entry like this one on [at] (#215): no receipts, no split
  /// group (a split is copied part by part into a new one).
  EntryDraft copyDraft(DateTime at) => EntryDraft(
    type: type,
    amount: amount.abs(),
    accountId: accountId,
    toAccountId: toAccountId,
    toAmount: toAmount,
    fxRateMicros: fxRateMicros,
    categoryId: categoryId,
    personId: personId,
    occurredAt: at,
    note: note,
    place: place,
    tags: tags,
    events: events,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    amount,
    accountId,
    toAccountId,
    toAmount,
    fxRateMicros,
    categoryId,
    personId,
    occurredAt,
    note,
    place,
    tags,
    events,
    attachments,
    splitGroup,
  ];
}

/// Everything needed to create or edit an entry.
class EntryDraft extends Equatable {
  const EntryDraft({
    required this.type,
    required this.amount,
    required this.occurredAt,
    this.accountId,
    this.toAccountId,
    this.toAmount,
    this.fxRateMicros,
    this.categoryId,
    this.personId,
    this.note = '',
    this.place,
    this.tags = const [],
    this.events = const [],
    this.keptAttachments = const [],
    this.newReceiptPaths = const [],
    this.splitGroup,
  });

  final TransactionType type;
  final Money amount;
  final DateTime occurredAt;
  final String? accountId;
  final String? toAccountId;
  final Money? toAmount;
  final int? fxRateMicros;
  final String? categoryId;
  final String? personId;
  final String note;
  final String? place;
  final List<String> tags;
  final List<String> events;

  /// Existing receipts to keep; any others on the entry are removed.
  final List<Attachment> keptAttachments;

  /// Picked image files to compress and attach.
  final List<String> newReceiptPaths;

  /// The split this is a part of; set by `saveSplit`.
  final String? splitGroup;

  bool get isTransfer => type == TransactionType.transfer;

  @override
  List<Object?> get props => [
    type,
    amount,
    occurredAt,
    accountId,
    toAccountId,
    toAmount,
    fxRateMicros,
    categoryId,
    personId,
    note,
    place,
    tags,
    events,
    keptAttachments,
    newReceiptPaths,
    splitGroup,
  ];

  /// This entry as one part of a split: its own category and amount; the
  /// receipts stay on the first part only.
  EntryDraft part({
    required String? categoryId,
    required Money amount,
    required bool first,
  }) => EntryDraft(
    type: type,
    amount: amount,
    occurredAt: occurredAt,
    accountId: accountId,
    categoryId: categoryId,
    note: note,
    place: place,
    tags: tags,
    events: events,
    keptAttachments: first ? keptAttachments : const [],
    newReceiptPaths: first ? newReceiptPaths : const [],
  );
}

/// Why [draft] cannot be saved, given its resolved accounts; null if valid.
EntryProblem? validateEntry(EntryDraft draft, {Account? from, Account? to}) {
  if (!draft.amount.isPositive) return EntryProblem.amountRequired;
  if (from == null) return EntryProblem.accountRequired;
  if (!draft.isTransfer) return null;
  if (to == null) return EntryProblem.destinationRequired;
  if (to.id == from.id) return EntryProblem.sameAccount;
  if (to.currency != from.currency &&
      (draft.toAmount == null || !draft.toAmount!.isPositive)) {
    return EntryProblem.conversionRequired;
  }
  return null;
}

/// An entry with the names needed to show it in a list.
class EntryView extends Equatable {
  const EntryView({
    required this.entry,
    required this.accountName,
    required this.accountCurrency,
    this.toAccountName,
    this.category,
    this.personName,
    this.splitIndex = 0,
    this.splitCount = 0,
    this.pairedWith,
  });

  final LedgerEntry entry;
  final String accountName;
  final Currency accountCurrency;
  final String? toAccountName;
  final Category? category;

  /// Udhaar entries: who the money went to or came from.
  final String? personName;

  /// A part of a split: which one (1-based) of how many; 0 otherwise.
  final int splitIndex;
  final int splitCount;

  /// One side of a transfer between people (DECISIONS #167): the other
  /// person's name. Ali's side (received) paid them; theirs (given) was
  /// paid by Ali.
  final String? pairedWith;

  bool get isPeopleTransfer => pairedWith != null;

  /// Who paid and who was paid, on either side.
  ({String from, String to})? get peoplePair => pairedWith == null
      ? null
      : entry.type == TransactionType.income
      ? (from: personName ?? '?', to: pairedWith!)
      : (from: pairedWith!, to: personName ?? '?');

  bool get isUdhaar => entry.personId != null;
  bool get isSplitPart => splitCount > 1 && !isPeopleTransfer;

  @override
  List<Object?> get props => [
    entry,
    accountName,
    accountCurrency,
    toAccountName,
    category,
    personName,
    splitIndex,
    splitCount,
    pairedWith,
  ];
}

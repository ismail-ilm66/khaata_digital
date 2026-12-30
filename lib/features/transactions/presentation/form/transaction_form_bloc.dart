import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/dates/calendar_day.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/ordering/by_use.dart';
import '../../../../core/money/amount_buffer.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/money/money.dart';
import '../../../accounts/domain/account.dart';
import '../../../accounts/domain/account_type.dart';
import '../../../categories/domain/category.dart';
import '../../../categories/domain/category_kind.dart';
import '../../../people/domain/person.dart';
import '../../../recurring/domain/recurrence.dart';
import '../../../recurring/domain/recurring_rule.dart';
import '../../../settings/domain/setting_key.dart';
import '../../../settings/domain/settings_repository.dart';
import '../../../to_pay/domain/planned_payment.dart';
import '../../../warranties/domain/warranty.dart';
import '../../domain/bill_split.dart';
import '../../domain/category_split.dart';
import '../../domain/ledger_entry.dart';
import '../../domain/transaction_type.dart';
import '../../domain/transactions_repository.dart';

// ── Events ────────────────────────────────────────────────────────────────

sealed class TransactionFormEvent {
  const TransactionFormEvent();
}

/// Opens the form empty, or pre-filled from entry [editId].
final class FormStarted extends TransactionFormEvent {
  const FormStarted({
    this.editId,
    this.copyOf,
    this.type = TransactionType.expense,
    this.toAccountType,
    this.accountId,
    this.udhaar,
    this.personId,
    this.amount,
    this.categoryId,
    this.note,
    this.plannedPaymentId,
  });
  final String? editId;

  /// Opens pre-filled from this entry, but as a new one dated now, with no
  /// receipts or warranty (Duplicate, #215).
  final String? copyOf;
  final TransactionType type;

  /// A transfer into the first account of this type (Home's Invest);
  /// a plain transfer when there is none.
  final AccountType? toAccountType;

  /// Opened from this account's page (#227): it starts picked.
  final String? accountId;

  /// Paying something from the To-pay list: its category and title, and
  /// the item to mark paid once the entry is saved.
  final String? categoryId;
  final String? note;
  final String? plannedPaymentId;

  /// Opens in udhaar mode in this direction (People screen actions).
  final UdhaarDirection? udhaar;
  final String? personId;

  /// Pre-filled amount (e.g. "Settle up").
  final Money? amount;
}

/// Switches to udhaar mode (money given to / received from a person).
final class UdhaarChosen extends TransactionFormEvent {
  const UdhaarChosen();
}

final class UdhaarDirectionChanged extends TransactionFormEvent {
  const UdhaarDirectionChanged(this.direction);
  final UdhaarDirection direction;
}

/// A person created from the editor: add to the list and select them.
final class PersonAdded extends TransactionFormEvent {
  const PersonAdded(this.person);
  final Person person;
}

final class PersonChanged extends TransactionFormEvent {
  const PersonChanged(this.personId);
  final String personId;
}

/// New expenses only: split the bill with [personIds] (empty = no split).
/// [added] are people created from the picker, to add to the list.
final class SplitPeopleChanged extends TransactionFormEvent {
  const SplitPeopleChanged(this.personIds, {this.added = const []});
  final List<String> personIds;
  final List<Person> added;
}

/// Splits the entry across categories (DECISIONS #159): its category
/// becomes the first of two lines, which takes the whole amount until
/// the user types its own.
final class CategorySplitStarted extends TransactionFormEvent {
  const CategorySplitStarted();
}

/// A split line's category or amount changed.
final class CategoryLineChanged extends TransactionFormEvent {
  const CategoryLineChanged(this.index, {this.categoryId, this.minor});
  final int index;
  final String? categoryId;
  final int? minor;
}

final class CategoryLineAdded extends TransactionFormEvent {
  const CategoryLineAdded();
}

/// Removes a line; with one left the entry is a plain one again.
final class CategoryLineRemoved extends TransactionFormEvent {
  const CategoryLineRemoved(this.index);
  final int index;
}

/// New entries only: repeat at [frequency] (null = once), optionally with
/// a bill reminder.
final class RepeatChanged extends TransactionFormEvent {
  const RepeatChanged(this.frequency, {this.remind = false});
  final RecurrenceFrequency? frequency;
  final bool remind;
}

final class TypeChanged extends TransactionFormEvent {
  const TypeChanged(this.type);
  final TransactionType type;
}

/// Text typed into an amount field (grouping commas allowed). Text that
/// isn't a valid amount for the currency is ignored.
final class AmountTyped extends TransactionFormEvent {
  const AmountTyped(this.text, {this.target = AmountTarget.amount});
  final String text;
  final AmountTarget target;
}

final class AccountChanged extends TransactionFormEvent {
  const AccountChanged(this.accountId);
  final String accountId;
}

final class ToAccountChanged extends TransactionFormEvent {
  const ToAccountChanged(this.accountId);
  final String accountId;
}

/// Tapping the selected category again clears it.
final class CategoryTapped extends TransactionFormEvent {
  const CategoryTapped(this.categoryId);
  final String categoryId;
}

final class DateChanged extends TransactionFormEvent {
  const DateChanged(this.local);
  final DateTime local;
}

final class NoteChanged extends TransactionFormEvent {
  const NoteChanged(this.note);
  final String note;
}

/// Comma-separated tags as typed.
final class TagsChanged extends TransactionFormEvent {
  const TagsChanged(this.raw);
  final String raw;
}

final class ReceiptAdded extends TransactionFormEvent {
  const ReceiptAdded(this.path);
  final String path;
}

final class ReceiptRemoved extends TransactionFormEvent {
  const ReceiptRemoved({this.attachment, this.path});
  final Attachment? attachment;
  final String? path;
}

/// Transfers: From and To change places, whatever each is.
final class TransferSwapped extends TransactionFormEvent {
  const TransferSwapped();
}

/// Transfers (DECISIONS #180): From (or, with [to], To) becomes [end], an
/// account or a person. [added] is a person just created from the picker.
final class TransferEndChanged extends TransactionFormEvent {
  const TransferEndChanged(this.end, {this.to = false, this.added});
  final TransferEnd end;
  final bool to;
  final Person? added;
}

/// Expenses: the warranty on what's bought (null: none). Saved with the
/// entry, starting on its day (DECISIONS #202).
final class WarrantyChanged extends TransactionFormEvent {
  const WarrantyChanged(this.draft);
  final WarrantyDraft? draft;
}

/// A split bill also needs its [shares], confirmed by the user.
final class FormSubmitted extends TransactionFormEvent {
  const FormSubmitted({this.shares});
  final List<SplitShare>? shares;
}

// ── State ─────────────────────────────────────────────────────────────────

enum AmountTarget { amount, toAmount }

enum FormStatus { loading, ready, saving, saved, failed }

/// One end of a transfer: an account or a person, by id.
typedef TransferEnd = ({String id, bool isPerson});

class TransactionFormState extends Equatable {
  const TransactionFormState({
    this.status = FormStatus.loading,
    this.editingId,
    this.copiedFrom,
    this.type = TransactionType.expense,
    this.amount = const AmountBuffer(),
    this.toAmount = const AmountBuffer(),
    this.accountId,
    this.toAccountId,
    this.categoryId,
    this.personId,
    this.place,
    required this.occurredAt,
    this.note = '',
    this.tags = const [],
    this.events = const [],
    this.keptAttachments = const [],
    this.newReceiptPaths = const [],
    this.accounts = const [],
    this.categories = const [],
    this.frequentCategoryIds = const [],
    this.frequentAccountIds = const [],
    this.homeCurrency = Currency.pkr,
    this.isUdhaar = false,
    this.people = const [],
    this.splitWith = const [],
    this.repeat,
    this.remind = false,
    this.problem,
    this.plannedPaymentId,
    this.lines = const [],
    this.splitGroup,
    this.firstLineAuto = true,
    this.toPersonId,
    this.pairIds,
    this.balances = const {},
    this.accountBalances = const {},
    this.warranty,
    this.warrantyOn,
  });

  final FormStatus status;
  final String? editingId;

  /// A Duplicate: when the entry it was copied from happened.
  final DateTime? copiedFrom;
  final TransactionType type;
  final AmountBuffer amount;

  /// Cross-currency transfers: what the destination receives.
  final AmountBuffer toAmount;
  final String? accountId;
  final String? toAccountId;
  final String? categoryId;

  /// The person in udhaar mode.
  final String? personId;
  final String? place;

  /// Local time.
  final DateTime occurredAt;
  final String note;
  final List<String> tags;

  /// Carried through edits untouched (no events UI; set by imports).
  final List<String> events;
  final List<Attachment> keptAttachments;
  final List<String> newReceiptPaths;

  /// Accounts to choose from (active, plus the edited entry's own).
  final List<Account> accounts;

  /// All active categories; [visibleCategories] filters by type.
  final List<Category> categories;

  /// Most-used category ids first (from history), for [quickCategories].
  final List<String> frequentCategoryIds;

  /// Most-used account ids first, for [accountsByUse].
  final List<String> frequentAccountIds;

  /// Shown on the amount until an account is chosen.
  final Currency homeCurrency;

  /// Udhaar mode: [type] is expense ("I gave") or income ("I received")
  /// and the entry is linked to [personId], with no category.
  final bool isUdhaar;
  final List<Person> people;

  /// People a new expense is split with; see [isSplit].
  final List<String> splitWith;

  /// New entries: repeat at this frequency (null = once).
  final RecurrenceFrequency? repeat;
  final bool remind;
  final EntryProblem? problem;

  /// The To-pay item this entry pays, marked paid when it's saved.
  final String? plannedPaymentId;

  /// Split across categories: one line per category (empty = not split).
  final List<CategoryLine> lines;

  /// The stored split being edited, if any.
  final String? splitGroup;

  /// The first line follows what the others leave until it's typed into.
  final bool firstLineAuto;

  /// A transfer's To when it's a person; [personId] is its From when
  /// that's a person (see [fromEnd]).
  final String? toPersonId;

  /// Editing one: the stored entries of each side.
  final ({String from, String to})? pairIds;

  /// Each person's balance with the user now, by person id: what a
  /// transfer between people will change it to is shown before saving.
  final Map<String, Map<Currency, Money>> balances;

  /// Each account's balance now, by account id: shown in the transfer
  /// picker and before → after for a loan.
  final Map<String, Money> accountBalances;

  /// The warranty on this expense, as it will be saved (its start and
  /// price follow the entry when saved).
  final WarrantyDraft? warranty;

  /// Editing: the entry the stored warranty is on, if it has one.
  final String? warrantyOn;

  /// Only an expense (not a loan) buys something with a warranty.
  bool get canWarranty =>
      type == TransactionType.expense && !isUdhaar && !isTransfer;

  /// [personId]'s balance in [currency] (+ they owe the user).
  Money balanceOf(String id, Currency currency) =>
      balances[id]?[currency] ?? Money.zero(currency);

  /// Where the user stands with person [id], for the transfer picker: in
  /// this entry's currency, else their first.
  Money standingWith(String id) =>
      balances[id]?[currency] ??
      balances[id]?.values.firstOrNull ??
      Money.zero(currency);

  /// From and To of a transfer: accounts, people, or one of each
  /// (DECISIONS #180), kept in the fields of what it saves as. People are
  /// [personId] (From) and [toPersonId] (To). [accountId] is From when
  /// From is an account, else the one account of a loan (To), or the
  /// account two people go through; [toAccountId] is To only between two
  /// accounts.
  TransferEnd? get fromEnd => personId != null
      ? (id: personId!, isPerson: true)
      : accountId == null
      ? null
      : (id: accountId!, isPerson: false);

  TransferEnd? get toEnd => toPersonId != null
      ? (id: toPersonId!, isPerson: true)
      : switch (personId != null ? accountId : toAccountId) {
          final id? => (id: id, isPerson: false),
          null => null,
        };

  /// A transfer between people (DECISIONS #167): [personId] paid
  /// [toPersonId] for the user. Saved as two loans through [accountId]
  /// that cancel out there: received from the payer, given to the payee.
  bool get isPeopleTransfer =>
      isTransfer && personId != null && toPersonId != null;

  /// A transfer between an account and a person is a loan (DECISIONS
  /// #180): given when the money goes to them, received when it comes
  /// from them; exactly what Loan mode saves.
  UdhaarDirection? get transferLoan => !isTransfer || isPeopleTransfer
      ? null
      : toPersonId != null
      ? UdhaarDirection.gave
      : personId != null
      ? UdhaarDirection.received
      : null;

  /// The account's balance now ([accountBalances]), in its currency.
  Money accountBalance(Account a) =>
      accountBalances[a.id] ?? Money.zero(a.currency);

  Person? get toPerson => people.where((p) => p.id == toPersonId).firstOrNull;

  bool get isCategorySplit => lines.isNotEmpty;

  /// Expenses and income, not with a bill split with people or a repeat
  /// (each of those saves differently).
  bool get canSplitCategories =>
      !isTransfer && !isUdhaar && splitWith.isEmpty && repeat == null;

  int get leftMinor => leftToAssign(money.minor, lines);

  /// Every line has a category and an amount, and they add up.
  bool get linesAddUp => lines.every((l) => l.isComplete) && leftMinor == 0;

  bool get isEditing => editingId != null;
  bool get isTransfer => type == TransactionType.transfer;
  UdhaarDirection get udhaarDirection => UdhaarDirection.of(type);
  Person? get person => people.where((p) => p.id == personId).firstOrNull;

  /// Only a new expense (not udhaar) can be split.
  bool get canSplit =>
      !isEditing &&
      !isUdhaar &&
      type == TransactionType.expense &&
      !isCategorySplit;
  bool get isSplit => canSplit && splitWith.isNotEmpty;

  List<Person> get splitPeople => [
    for (final id in splitWith) ?people.where((p) => p.id == id).firstOrNull,
  ];

  /// The bill in equal shares, the user's own first.
  List<SplitShare> get evenShares {
    final ids = [null, for (final p in splitPeople) p.id];
    final parts = evenSplit(money, ids.length);
    return [for (final (i, id) in ids.indexed) SplitShare(id, parts[i])];
  }

  Account? _find(String? id) {
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  Account? get account => _find(accountId);
  Account? get toAccount => _find(toAccountId);
  Currency get currency => account?.currency ?? homeCurrency;
  Currency get toCurrency => toAccount?.currency ?? currency;

  bool get crossCurrency =>
      isTransfer && toAccount != null && toAccount!.currency != currency;

  Money get money => amount.toMoney(currency);
  Money get toMoney => toAmount.toMoney(toCurrency);

  /// Derived rate (destination units per source unit, micros), shown under
  /// a cross-currency transfer; null until both amounts are typed.
  int? get rateMicros {
    if (!crossCurrency || !money.isPositive || !toMoney.isPositive) return null;
    final scale = BigInt.from(
      10,
    ).pow(6 + currency.decimals - toCurrency.decimals);
    final r = BigInt.from(toMoney.minor) * scale ~/ BigInt.from(money.minor);
    return r.toInt();
  }

  List<Category> get visibleCategories {
    final kind = type == TransactionType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    return [
      for (final c in categories)
        if (c.kind == kind) c,
    ];
  }

  List<Account> get accountsByUse =>
      sortByUse(accounts, (a) => a.id, frequentAccountIds);

  /// The full category list (the "All" grid), most-used first.
  List<Category> get categoriesByUse =>
      sortByUse(visibleCategories, (c) => c.id, frequentCategoryIds);

  /// Fits one row on every phone alongside "All" — no hidden overflow.
  static const int quickCount = 4;

  /// The one-tap row: most-used categories of this type, topped up in
  /// seed order. A selection made from "All" is always shown, first.
  List<Category> get quickCategories {
    final visible = visibleCategories;
    final byId = {for (final c in visible) c.id: c};
    final ordered = <Category>{
      for (final id in frequentCategoryIds)
        if (byId[id] != null) byId[id]!,
      ...visible,
    }.take(quickCount).toList();
    final selected = byId[categoryId];
    if (selected == null || ordered.contains(selected)) return ordered;
    return [selected, ...ordered.take(quickCount - 1)];
  }

  Category? get selectedCategory =>
      visibleCategories.where((c) => c.id == categoryId).firstOrNull;

  int get receiptCount => keptAttachments.length + newReceiptPaths.length;

  /// What's missing before saving, checked when Save is tapped (the
  /// amount instead keeps Save disabled until it's typed).
  EntryProblem? get missing {
    if (isTransfer) {
      final (from, to) = (fromEnd, toEnd);
      if (from == null) return EntryProblem.accountRequired;
      if (to == null) return EntryProblem.destinationRequired;
      if (from == to) {
        return from.isPerson
            ? EntryProblem.samePerson
            : EntryProblem.sameAccount;
      }
      // Two people still need the account it's recorded through.
      return account == null ? EntryProblem.accountRequired : null;
    }
    if (account == null) return EntryProblem.accountRequired;
    if (isUdhaar && personId == null) return EntryProblem.personRequired;
    if (isCategorySplit) {
      if (lines.any((l) => l.categoryId == null)) {
        return EntryProblem.categoryRequired;
      }
      return linesAddUp ? null : EntryProblem.splitMismatch;
    }
    if (!isTransfer && !isUdhaar && selectedCategory == null) {
      return EntryProblem.categoryRequired;
    }
    return null;
  }

  /// A split saves only once its lines add up to the total.
  bool get canSave =>
      status == FormStatus.ready &&
      money.isPositive &&
      (!isCategorySplit || linesAddUp);

  EntryDraft toDraft() {
    final loan = transferLoan;
    return EntryDraft(
      type: loan?.type ?? type,
      amount: money,
      accountId: accountId,
      toAccountId: isTransfer && loan == null ? toAccountId : null,
      toAmount: crossCurrency ? toMoney : null,
      fxRateMicros: crossCurrency ? rateMicros : null,
      categoryId: isTransfer || isUdhaar ? null : categoryId,
      personId: isUdhaar
          ? personId
          : loan == null
          ? null
          : personId ?? toPersonId,
      place: place,
      occurredAt: occurredAt.toUtc(),
      note: note.trim(),
      tags: tags,
      events: events,
      keptAttachments: keptAttachments,
      newReceiptPaths: newReceiptPaths,
    );
  }

  TransactionFormState copyWith({
    FormStatus? status,
    String? editingId,
    TransactionType? type,
    AmountBuffer? amount,
    AmountBuffer? toAmount,
    String? Function()? accountId,
    String? Function()? toAccountId,
    String? Function()? categoryId,
    String? Function()? personId,
    String? place,
    DateTime? occurredAt,
    String? note,
    List<String>? tags,
    List<Attachment>? keptAttachments,
    List<String>? newReceiptPaths,
    List<Account>? accounts,
    List<Category>? categories,
    List<String>? frequentCategoryIds,
    List<String>? frequentAccountIds,
    Currency? homeCurrency,
    bool? isUdhaar,
    List<Person>? people,
    List<String>? splitWith,
    RecurrenceFrequency? Function()? repeat,
    bool? remind,
    EntryProblem? Function()? problem,
    List<CategoryLine>? lines,
    String? Function()? splitGroup,
    bool? firstLineAuto,
    String? Function()? toPersonId,
    WarrantyDraft? Function()? warranty,
  }) => TransactionFormState(
    status: status ?? this.status,
    editingId: editingId ?? this.editingId,
    copiedFrom: copiedFrom,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    toAmount: toAmount ?? this.toAmount,
    accountId: accountId != null ? accountId() : this.accountId,
    toAccountId: toAccountId != null ? toAccountId() : this.toAccountId,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    personId: personId != null ? personId() : this.personId,
    place: place ?? this.place,
    occurredAt: occurredAt ?? this.occurredAt,
    note: note ?? this.note,
    tags: tags ?? this.tags,
    events: events,
    keptAttachments: keptAttachments ?? this.keptAttachments,
    newReceiptPaths: newReceiptPaths ?? this.newReceiptPaths,
    accounts: accounts ?? this.accounts,
    categories: categories ?? this.categories,
    frequentCategoryIds: frequentCategoryIds ?? this.frequentCategoryIds,
    frequentAccountIds: frequentAccountIds ?? this.frequentAccountIds,
    homeCurrency: homeCurrency ?? this.homeCurrency,
    isUdhaar: isUdhaar ?? this.isUdhaar,
    people: people ?? this.people,
    splitWith: splitWith ?? this.splitWith,
    repeat: repeat != null ? repeat() : this.repeat,
    remind: remind ?? this.remind,
    problem: problem != null ? problem() : this.problem,
    plannedPaymentId: plannedPaymentId,
    lines: lines ?? this.lines,
    splitGroup: splitGroup != null ? splitGroup() : this.splitGroup,
    firstLineAuto: firstLineAuto ?? this.firstLineAuto,
    toPersonId: toPersonId != null ? toPersonId() : this.toPersonId,
    pairIds: pairIds,
    balances: balances,
    accountBalances: accountBalances,
    warranty: warranty != null ? warranty() : this.warranty,
    warrantyOn: warrantyOn,
  );

  @override
  List<Object?> get props => [
    status,
    editingId,
    copiedFrom,
    type,
    amount,
    toAmount,
    accountId,
    toAccountId,
    categoryId,
    personId,
    place,
    occurredAt,
    note,
    tags,
    events,
    keptAttachments,
    newReceiptPaths,
    accounts,
    categories,
    frequentCategoryIds,
    frequentAccountIds,
    homeCurrency,
    isUdhaar,
    people,
    splitWith,
    repeat,
    remind,
    problem,
    plannedPaymentId,
    lines,
    splitGroup,
    firstLineAuto,
    toPersonId,
    pairIds,
    balances,
    accountBalances,
    warranty,
    warrantyOn,
  ];
}

// ── Bloc ──────────────────────────────────────────────────────────────────

/// Drives the Add / Edit transaction sheet (spec 3.2 #3).
@injectable
class TransactionFormBloc
    extends Bloc<TransactionFormEvent, TransactionFormState> {
  TransactionFormBloc(
    this._transactions,
    this._accounts,
    this._categories,
    this._settings,
    this._people,
    this._recurring,
    this._reminders,
    this._toPay,
    this._warranties,
  ) : super(TransactionFormState(occurredAt: DateTime.now())) {
    on<FormStarted>(_onStarted);
    on<TypeChanged>(_onType);
    on<AmountTyped>(_onAmount);
    on<AccountChanged>(_onAccount);
    on<ToAccountChanged>(
      (e, emit) =>
          emit(_withEnds(state.fromEnd, (id: e.accountId, isPerson: false))),
    );
    on<CategoryTapped>(
      (e, emit) => emit(
        state.copyWith(
          categoryId: () =>
              state.categoryId == e.categoryId ? null : e.categoryId,
          problem: () => null,
        ),
      ),
    );
    on<DateChanged>((e, emit) => emit(state.copyWith(occurredAt: e.local)));
    on<NoteChanged>((e, emit) => emit(state.copyWith(note: e.note)));
    on<TagsChanged>((e, emit) => emit(state.copyWith(tags: parseTags(e.raw))));
    on<ReceiptAdded>(
      (e, emit) => emit(
        state.copyWith(newReceiptPaths: [...state.newReceiptPaths, e.path]),
      ),
    );
    on<ReceiptRemoved>(_onReceiptRemoved);
    on<TransferSwapped>(_onSwap);
    on<UdhaarChosen>(_onUdhaar);
    on<UdhaarDirectionChanged>(
      (e, emit) =>
          emit(state.copyWith(type: e.direction.type, problem: () => null)),
    );
    on<PersonChanged>(
      (e, emit) =>
          emit(state.copyWith(personId: () => e.personId, problem: () => null)),
    );
    on<PersonAdded>(
      (e, emit) => emit(
        state.copyWith(
          people: [...state.people, e.person],
          personId: () => e.person.id,
          problem: () => null,
        ),
      ),
    );
    on<SplitPeopleChanged>(
      (e, emit) => emit(
        state.copyWith(
          people: [...state.people, ...e.added],
          splitWith: e.personIds,
          // A split saves several entries; a repeat rule holds only one.
          repeat: e.personIds.isEmpty ? null : () => null,
        ),
      ),
    );
    on<CategorySplitStarted>((e, emit) {
      if (!state.canSplitCategories || state.isCategorySplit) return;
      emit(
        state.copyWith(
          lines: [
            CategoryLine(
              categoryId: state.categoryId,
              minor: state.money.minor,
            ),
            const CategoryLine(),
          ],
          firstLineAuto: true,
          problem: () => null,
        ),
      );
    });
    on<CategoryLineChanged>((e, emit) {
      if (e.index >= state.lines.length) return;
      final lines = [...state.lines];
      lines[e.index] = lines[e.index].copyWith(
        categoryId: e.categoryId == null ? null : () => e.categoryId,
        minor: e.minor,
      );
      final typedFirst = e.index == 0 && e.minor != null;
      final auto = state.firstLineAuto && !typedFirst;
      emit(
        state.copyWith(
          lines: auto ? balanceFirst(state.money.minor, lines) : lines,
          firstLineAuto: auto,
          problem: () => null,
        ),
      );
    });
    on<CategoryLineAdded>(
      (e, emit) =>
          emit(state.copyWith(lines: [...state.lines, const CategoryLine()])),
    );
    on<CategoryLineRemoved>((e, emit) {
      final lines = [...state.lines]..removeAt(e.index);
      if (lines.length == 1) {
        // One line is just an entry with that category.
        emit(
          state.copyWith(
            lines: const [],
            categoryId: () => lines.single.categoryId,
            // An edited split keeps the part that's left.
            editingId: lines.single.id,
            problem: () => null,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          lines: state.firstLineAuto
              ? balanceFirst(state.money.minor, lines)
              : lines,
          problem: () => null,
        ),
      );
    });
    on<RepeatChanged>(
      (e, emit) =>
          emit(state.copyWith(repeat: () => e.frequency, remind: e.remind)),
    );
    on<TransferEndChanged>(
      (e, emit) => emit(
        e.to
            ? _withEnds(state.fromEnd, e.end, added: e.added)
            : _withEnds(e.end, state.toEnd, added: e.added),
      ),
    );
    on<WarrantyChanged>(
      (e, emit) => emit(state.copyWith(warranty: () => e.draft)),
    );
    on<FormSubmitted>(_onSubmit);
  }

  final TransactionsRepository _transactions;
  final AccountsRepository _accounts;
  final CategoriesRepository _categories;
  final SettingsRepository _settings;
  final PeopleRepository _people;
  final RecurringRepository _recurring;
  final ReminderScheduler _reminders;
  final ToPayRepository _toPay;
  final WarrantiesRepository _warranties;

  /// Splits "office, lunch,  Office" → ["office", "lunch"] (case-insensitive
  /// de-dupe, order kept).
  static List<String> parseTags(String raw) {
    final seen = <String>{};
    return [
      for (final t in raw.split(','))
        if (t.trim().isNotEmpty && seen.add(t.trim().toLowerCase())) t.trim(),
    ];
  }

  Future<void> _onStarted(
    FormStarted e,
    Emitter<TransactionFormState> emit,
  ) async {
    final categories = await _categories.all();
    // Most used first, unless the user arranged them (#211).
    final frequent = await _settings.read(SettingKey.categoriesByUse) == 'false'
        ? const <String>[]
        : await _transactions.frequentCategoryIds(limit: 200);
    final frequentAccounts = await _transactions.frequentAccountIds();
    final home = Currency.of(await _settings.read(SettingKey.currencyCode));
    final accountSummaries = (await _accounts.watchOverview().first).accounts;
    final overview = (await _people.watchOverview().first).people;
    final people = [for (final p in overview) p.person];
    final balances = {for (final p in overview) p.person.id: p.balance};
    final accounts = [for (final s in accountSummaries) s.account];
    final accountBalances = {
      for (final s in accountSummaries) s.account.id: s.balance,
    };

    if (e.editId ?? e.copyOf case final id?) {
      final copy = e.editId == null;
      var entry = await _transactions.byId(id);
      if (entry == null) {
        emit(state.copyWith(status: FormStatus.failed));
        return;
      }
      // A part of a split opens the whole split, its first part leading.
      final group = entry.splitGroup;
      final parts = group == null
          ? const <LedgerEntry>[]
          : await _transactions.splitParts(group);
      if (parts.length > 1) entry = parts.first;
      // Two loans with two people through one account, one each way: a
      // transfer between people.
      final received = parts
          .where((p) => p.personId != null && p.type == TransactionType.income)
          .firstOrNull;
      final gave = parts
          .where((p) => p.personId != null && p.type == TransactionType.expense)
          .firstOrNull;
      final pair = parts.length == 2 && received != null && gave != null;
      if (pair) entry = received;
      // An archived account still shows on its old entries.
      for (final needed in [entry.accountId, entry.toAccountId]) {
        if (needed != null && !accounts.any((a) => a.id == needed)) {
          final a = await _accounts.byId(needed);
          if (a != null) accounts.add(a);
        }
      }
      final split = parts.length > 1 && !pair;
      final warranty = copy ? null : await _warranties.forTransaction(entry.id);
      emit(
        TransactionFormState(
          status: FormStatus.ready,
          editingId: copy ? null : entry.id,
          copiedFrom: copy ? entry.occurredAt.toLocal() : null,
          type: pair ? TransactionType.transfer : entry.type,
          amount: AmountBuffer.fromMoney(
            split
                ? Money(
                    parts.fold(0, (sum, p) => sum + p.amount.minor),
                    entry.amount.currency,
                  )
                : entry.amount,
          ),
          toAmount: entry.toAmount == null
              ? const AmountBuffer()
              : AmountBuffer.fromMoney(entry.toAmount!),
          accountId: entry.accountId,
          toAccountId: entry.toAccountId,
          categoryId: entry.categoryId,
          personId: entry.personId,
          place: entry.place,
          occurredAt: copy ? DateTime.now() : entry.occurredAt.toLocal(),
          note: entry.note,
          tags: entry.tags,
          events: entry.events,
          keptAttachments: copy ? const [] : entry.attachments,
          accounts: accounts,
          categories: categories,
          frequentCategoryIds: frequent,
          frequentAccountIds: frequentAccounts,
          homeCurrency: home,
          isUdhaar: !pair && entry.personId != null,
          people: people,
          splitGroup: copy ? null : group,
          firstLineAuto: false,
          balances: balances,
          accountBalances: accountBalances,
          toPersonId: pair ? gave.personId : null,
          pairIds: pair && !copy ? (from: received.id, to: gave.id) : null,
          warranty: warranty?.toDraft(),
          warrantyOn: warranty?.transactionId,
          lines: split
              ? [
                  for (final p in parts)
                    CategoryLine(
                      id: copy ? null : p.id,
                      categoryId: p.categoryId,
                      minor: p.amount.minor,
                    ),
                ]
              : const [],
        ),
      );
      return;
    }

    // Nothing is pre-chosen: the account is picked each time, on purpose.
    // Opened from an account's own page, that account is the obvious one.
    final base = TransactionFormState(
      status: FormStatus.ready,
      accountId: accounts.any((a) => a.id == e.accountId) ? e.accountId : null,
      occurredAt: DateTime.now(),
      accounts: accounts,
      categories: categories,
      frequentCategoryIds: frequent,
      frequentAccountIds: frequentAccounts,
      homeCurrency: home,
      people: people,
      balances: balances,
      accountBalances: accountBalances,
    );
    if (e.udhaar != null || e.personId != null) {
      final direction = e.udhaar ?? UdhaarDirection.gave;
      emit(
        base.copyWith(
          isUdhaar: true,
          type: direction.type,
          personId: () => e.personId,
          amount: e.amount == null ? null : AmountBuffer.fromMoney(e.amount!),
        ),
      );
      return;
    }
    if (e.plannedPaymentId != null) {
      final category = categories
          .where((c) => c.id == e.categoryId && c.kind == CategoryKind.expense)
          .firstOrNull;
      emit(
        TransactionFormState(
          status: FormStatus.ready,
          occurredAt: DateTime.now(),
          accounts: accounts,
          categories: categories,
          frequentCategoryIds: frequent,
          frequentAccountIds: frequentAccounts,
          homeCurrency: home,
          people: people,
          amount: e.amount == null
              ? const AmountBuffer()
              : AmountBuffer.fromMoney(e.amount!),
          categoryId: category?.id,
          note: e.note ?? '',
          plannedPaymentId: e.plannedPaymentId,
        ),
      );
      return;
    }
    final into = e.type == TransactionType.transfer && e.toAccountType != null
        ? accounts.where((a) => a.type == e.toAccountType).firstOrNull
        : null;
    emit(
      e.type == TransactionType.expense
          ? base
          : _withType(base.copyWith(toAccountId: () => into?.id), e.type),
    );
  }

  void _onType(TypeChanged e, Emitter<TransactionFormState> emit) => emit(
    _withType(
      state.copyWith(
        isUdhaar: false,
        personId: () => null,
        toPersonId: () => null,
        splitWith: [],
        // A transfer has no categories; another kind needs its own.
        lines: e.type == TransactionType.transfer
            ? const []
            : e.type == state.type
            ? state.lines
            : [for (final l in state.lines) l.copyWith(categoryId: () => null)],
      ),
      e.type,
    ),
  );

  void _onUdhaar(UdhaarChosen e, Emitter<TransactionFormState> emit) => emit(
    state.copyWith(
      isUdhaar: true,
      toPersonId: () => null,
      type: TransactionType.expense,
      splitWith: [],
      lines: const [],
      categoryId: () => null,
      toAccountId: () => null,
      toAmount: const AmountBuffer(),
      problem: () => null,
    ),
  );

  /// Switching type drops a category of the wrong kind and, for transfers,
  /// a destination that is the same as the source.
  TransactionFormState _withType(TransactionFormState s, TransactionType type) {
    var next = s.copyWith(type: type, problem: () => null);
    final selected = next.categories
        .where((c) => c.id == next.categoryId)
        .firstOrNull;
    if (selected != null && !next.visibleCategories.contains(selected)) {
      next = next.copyWith(categoryId: () => null);
    }
    if (type == TransactionType.transfer &&
        next.toAccountId != null &&
        next.toAccountId == next.accountId) {
      next = next.copyWith(toAccountId: () => null);
    }
    return next;
  }

  void _onAmount(AmountTyped e, Emitter<TransactionFormState> emit) {
    if (e.target == AmountTarget.toAmount) {
      if (!state.crossCurrency) return;
      final typed = AmountBuffer.typed(e.text, state.toCurrency);
      if (typed != null) emit(state.copyWith(toAmount: typed));
      return;
    }
    final typed = AmountBuffer.typed(e.text, state.currency);
    if (typed != null) {
      final next = state.copyWith(amount: typed, problem: () => null);
      emit(
        next.isCategorySplit && next.firstLineAuto
            ? next.copyWith(lines: balanceFirst(next.money.minor, next.lines))
            : next,
      );
    }
  }

  /// The typed amount, or none if it has more decimals than [account]'s
  /// currency allows.
  AmountBuffer _amountFor(Account account) =>
      Money.parse(
            state.amount.text.isEmpty ? '0' : state.amount.text,
            account.currency,
          ) ==
          null
      ? const AmountBuffer()
      : state.amount;

  void _onAccount(AccountChanged e, Emitter<TransactionFormState> emit) {
    final s = state;
    // A transfer's From, unless it's the account two people go through.
    if (s.isTransfer && !s.isPeopleTransfer) {
      final end = (id: e.accountId, isPerson: false);
      // Picking the destination as the source swaps the two.
      emit(_withEnds(end, s.toEnd == end ? s.fromEnd : s.toEnd));
      return;
    }
    final account = s.accounts.firstWhere((a) => a.id == e.accountId);
    emit(
      s.copyWith(
        accountId: () => e.accountId,
        amount: _amountFor(account),
        problem: () => null,
      ),
    );
  }

  /// A transfer from [from] to [to] (DECISIONS #180), each an account, a
  /// person, or not chosen yet, written into the fields of what it saves
  /// as (see [TransactionFormState.fromEnd]).
  TransactionFormState _withEnds(
    TransferEnd? from,
    TransferEnd? to, {
    Person? added,
  }) {
    final s = state;
    String? accountOf(TransferEnd? end) =>
        end == null || end.isPerson ? null : end.id;
    final fromPerson = from?.isPerson ?? false;
    final toPerson = to?.isPerson ?? false;
    final twoPeople = fromPerson && toPerson;
    // Two people go through the account chosen last, if any.
    final accountId = twoPeople
        ? s.accountId
        : accountOf(fromPerson ? to : from);
    final account = s.accounts.where((a) => a.id == accountId).firstOrNull;
    return s.copyWith(
      people: added == null ? null : [...s.people, added],
      personId: () => fromPerson ? from!.id : null,
      toPersonId: () => toPerson ? to!.id : null,
      accountId: () => accountId,
      toAccountId: () => fromPerson ? null : accountOf(to),
      amount: account == null ? null : _amountFor(account),
      // Two loans can't repeat as one rule.
      repeat: twoPeople ? () => null : null,
      problem: () => null,
    );
  }

  void _onSwap(TransferSwapped e, Emitter<TransactionFormState> emit) {
    final s = state;
    if (s.fromEnd == null && s.toEnd == null) return;
    // The typed amount only survives if it's still in the right currency.
    final keep = !s.crossCurrency;
    emit(
      _withEnds(s.toEnd, s.fromEnd).copyWith(
        amount: keep ? null : const AmountBuffer(),
        toAmount: const AmountBuffer(),
      ),
    );
  }

  void _onReceiptRemoved(ReceiptRemoved e, Emitter<TransactionFormState> emit) {
    emit(
      state.copyWith(
        keptAttachments: [
          for (final a in state.keptAttachments)
            if (a != e.attachment) a,
        ],
        newReceiptPaths: [
          for (final p in state.newReceiptPaths)
            if (p != e.path) p,
        ],
      ),
    );
  }

  /// The parts to save: one per line, or (a split brought back to one
  /// line) the single entry, which ends the split.
  List<({String? id, EntryDraft draft})> _categoryParts(EntryDraft draft) =>
      state.isCategorySplit
      ? [
          for (final (i, line) in state.lines.indexed)
            (
              id: line.id,
              draft: draft.part(
                categoryId: line.categoryId,
                amount: Money(line.minor, draft.amount.currency),
                first: i == 0,
              ),
            ),
        ]
      : [(id: state.editingId, draft: draft)];

  /// Between people: received from the payer, given to the payee, the
  /// same amount through the same account, so its balance doesn't move.
  /// Receipts go with the first.
  List<({String? id, EntryDraft draft})> _peopleParts() {
    final s = state;
    EntryDraft side(TransactionType type, String personId, bool first) =>
        EntryDraft(
          type: type,
          amount: s.money,
          accountId: s.accountId,
          personId: personId,
          place: s.place,
          occurredAt: s.occurredAt.toUtc(),
          note: s.note.trim(),
          tags: s.tags,
          events: s.events,
          keptAttachments: first ? s.keptAttachments : const [],
          newReceiptPaths: first ? s.newReceiptPaths : const [],
        );
    return [
      (
        id: s.pairIds?.from,
        draft: side(TransactionType.income, s.personId!, true),
      ),
      (
        id: s.pairIds?.to,
        draft: side(TransactionType.expense, s.toPersonId!, false),
      ),
    ];
  }

  /// Puts the warranty on [saved] (the entry that holds the receipts),
  /// starting on the entry's day at the bill's price; takes it off when
  /// removed, or when the entry is no longer an expense.
  Future<void> _saveWarranty(String saved, EntryDraft entry) async {
    final was = state.warrantyOn;
    final chosen = state.canWarranty ? state.warranty : null;
    if (was != null && was != saved) {
      await _warranties.saveForTransaction(was, null);
    }
    if (chosen == null && was != saved) return;
    if (chosen == null) {
      await _warranties.saveForTransaction(saved, null);
      return;
    }
    final day = CalendarDay.of(state.occurredAt);
    var draft = chosen.startingOn(day).withPrice(state.money);
    // The date moved past a picked end: it ends the day it starts.
    if (draft.months == null && draft.end.isBefore(day)) {
      draft = WarrantyDraft(
        item: draft.item,
        shop: draft.shop,
        start: day,
        pickedEnd: day,
        price: draft.price,
        note: draft.note,
      );
    }
    if (draft.item.trim().isEmpty) {
      final name = entry.note.trim().isNotEmpty
          ? entry.note.trim()
          : state.selectedCategory?.name ?? '';
      draft = draft.withItem(name.isEmpty ? '—' : name);
    }
    await _warranties.saveForTransaction(saved, draft);
  }

  Future<void> _onSubmit(
    FormSubmitted e,
    Emitter<TransactionFormState> emit,
  ) async {
    if (state.status == FormStatus.saving) return;
    if (state.missing case final problem?) {
      emit(state.copyWith(problem: () => problem));
      return;
    }
    final shares = e.shares;
    if (state.isSplit &&
        (shares == null || !sharesAddUp(state.money, shares))) {
      return; // The editor asks for the shares first.
    }
    emit(state.copyWith(status: FormStatus.saving, problem: () => null));
    try {
      final draft = state.toDraft();
      final saved = state.isPeopleTransfer
          ? (await _transactions.saveSplit(
              _peopleParts(),
              group: state.splitGroup,
            )).first
          : state.isSplit
          ? (await _transactions.saveAll(splitDrafts(draft, shares!))).last
          : state.isCategorySplit || state.splitGroup != null
          ? (await _transactions.saveSplit(
              _categoryParts(draft),
              group: state.splitGroup,
            )).first
          : await _transactions.save(draft, id: state.editingId);
      await _saveWarranty(saved, draft);
      if (state.plannedPaymentId case final planned?) {
        await _toPay.markPaid(
          planned,
          transactionId: saved,
          at: draft.occurredAt,
        );
      }
      if (state.repeat case final frequency?
          when !state.isEditing &&
              !state.isSplit &&
              !state.isCategorySplit &&
              !state.isPeopleTransfer) {
        await _recurring.create(draft, frequency, remind: state.remind);
        try {
          await _reminders.sync(await _recurring.active());
        } catch (_) {
          // Reminders are best-effort; the entry and rule are saved.
        }
      }
      emit(state.copyWith(status: FormStatus.saved));
    } on ValidationFailure catch (f) {
      emit(state.copyWith(status: FormStatus.ready, problem: () => f.problem));
    } on StorageFailure {
      // Signal the failure (the sheet shows a message), then allow a retry.
      emit(state.copyWith(status: FormStatus.failed));
      emit(state.copyWith(status: FormStatus.ready));
    }
  }
}

import 'package:equatable/equatable.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import 'account_type.dart';

class Account extends Equatable {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingBalance,
    this.iconKey,
    this.color,
    this.excludeFromTotal = false,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final AccountType type;
  final Currency currency;
  final Money openingBalance;

  /// An [AccountPreset] key, when created from the picker.
  final String? iconKey;
  final int? color;
  final bool excludeFromTotal;
  final bool isArchived;

  AccountDraft toDraft() => AccountDraft(
    name: name,
    type: type,
    currency: currency,
    openingBalance: openingBalance,
    iconKey: iconKey,
    color: color,
    excludeFromTotal: excludeFromTotal,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    currency,
    openingBalance,
    iconKey,
    color,
    excludeFromTotal,
    isArchived,
  ];
}

/// The editable fields of an account (create and edit).
class AccountDraft extends Equatable {
  const AccountDraft({
    required this.name,
    required this.type,
    required this.currency,
    required this.openingBalance,
    this.iconKey,
    this.color,
    this.excludeFromTotal = false,
  });

  final String name;
  final AccountType type;
  final Currency currency;
  final Money openingBalance;
  final String? iconKey;
  final int? color;
  final bool excludeFromTotal;

  AccountDraft copyWith({
    String? name,
    AccountType? type,
    Currency? currency,
    Money? openingBalance,
    bool? excludeFromTotal,
    String? Function()? iconKey,
  }) => AccountDraft(
    name: name ?? this.name,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    openingBalance: openingBalance ?? this.openingBalance,
    iconKey: iconKey == null ? this.iconKey : iconKey(),
    color: color,
    excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
  );

  @override
  List<Object?> get props => [
    name,
    type,
    currency,
    openingBalance,
    iconKey,
    color,
    excludeFromTotal,
  ];
}

class AccountSummary extends Equatable {
  const AccountSummary(this.account, this.balance);

  final Account account;

  /// Current balance in the account's own currency.
  final Money balance;

  @override
  List<Object?> get props => [account, balance];
}

class AccountsOverview extends Equatable {
  const AccountsOverview({required this.accounts, required this.netWorth});

  static const empty = AccountsOverview(accounts: [], netWorth: {});

  /// Active accounts in user order.
  final List<AccountSummary> accounts;

  /// Per currency; excludes accounts marked "exclude from total".
  final Map<Currency, Money> netWorth;

  @override
  List<Object?> get props => [accounts, netWorth];
}

/// One account's statement (DECISIONS #166): its balance now, the
/// balance after each entry, and each entry's effect on it.
class AccountStatement extends Equatable {
  const AccountStatement({
    required this.account,
    required this.balance,
    required this.after,
    required this.moves,
  });

  final Account account;
  final Money balance;

  /// Balance after each entry, by entry id.
  final Map<String, Money> after;

  /// Each entry's effect (− out, + in) and when it happened, oldest first.
  final List<({String id, DateTime at, int delta})> moves;

  /// Money into the account within [range]: income, transfers in, loans
  /// received, upward adjustments.
  Money moneyIn(DateRange range) => _sum(range, (d) => d > 0);

  /// Money out of the account within [range], as a positive amount.
  Money moneyOut(DateRange range) => -_sum(range, (d) => d < 0);

  /// The account over [range] (null = all time) for its statement
  /// (DECISIONS #181): the balance before it, then each entry in it,
  /// oldest first, with its effect and the balance after.
  ({
    Money opening,
    List<({String id, DateTime at, Money delta, Money after})> lines,
  })
  over(DateRange? range) {
    var opening = account.openingBalance;
    final lines = <({String id, DateTime at, Money delta, Money after})>[];
    for (final m in moves) {
      final at = m.at.toLocal();
      if (range != null && at.isBefore(range.start)) {
        opening = after[m.id]!;
      } else if (range == null || at.isBefore(range.end)) {
        lines.add((
          id: m.id,
          at: m.at,
          delta: Money(m.delta, account.currency),
          after: after[m.id]!,
        ));
      }
    }
    return (opening: opening, lines: lines);
  }

  /// What the account opened at over [range] and what it closed at
  /// (#193: an account's page, a month at a time).
  ({Money opened, Money closed}) bounds(DateRange range) {
    final o = over(range);
    return (
      opened: o.opening,
      closed: o.lines.isEmpty ? o.opening : o.lines.last.after,
    );
  }

  /// When its oldest entry happened; null with none.
  DateTime? get firstAt => moves.isEmpty ? null : moves.first.at;

  Money _sum(DateRange range, bool Function(int) take) => Money(
    moves
        .where((m) => take(m.delta) && range.contains(m.at))
        .fold(0, (sum, m) => sum + m.delta),
    account.currency,
  );

  @override
  List<Object?> get props => [account, balance, after, moves];
}

abstract interface class AccountsRepository {
  /// Balances now, or as they stood just [before] a moment (#186).
  Stream<AccountsOverview> watchOverview({DateTime? before});

  /// Null once the account is gone.
  Stream<AccountStatement?> watchStatement(String id);
  Stream<List<Account>> watchArchived();
  Future<Account?> byId(String id);

  /// Throws [DuplicateNameFailure] when an active account has the name.
  Future<String> create(AccountDraft draft);

  /// Throws [DuplicateNameFailure] when another active account has the name.
  Future<void> update(String id, AccountDraft draft);

  Future<void> archive(String id);

  /// Throws [DuplicateNameFailure] if the name was reused meanwhile.
  Future<void> unarchive(String id);
  Future<void> reorder(List<String> orderedIds);
}

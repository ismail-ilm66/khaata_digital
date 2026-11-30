import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/columns.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/domain/account_type.dart';
import '../../backup/data/backup_service.dart';
import '../../people/domain/person.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../../transactions/domain/transaction_type.dart';

/// Why a change can't go ahead; the review page says so instead.
enum ConvertBlock {
  /// Repeating entries use it: change or stop them first.
  repeating,

  /// Its entries are in more than one currency; an account has one.
  currencies,

  /// Expenses on the account need another account in its currency to go
  /// through, and there is none.
  noThroughAccount,

  /// An account with that name already exists.
  nameTaken,
}

/// What moving an account to People will do (DECISIONS #168).
class AccountToPersonPlan {
  const AccountToPersonPlan({
    required this.account,
    required this.transfers,
    required this.paidByThem,
    required this.adjustments,
    required this.joins,
    required this.after,
    required this.through,
    this.block,
  });

  final Account account;

  /// Transfers to and from it: become loans with the person.
  final int transfers;

  /// Expenses, income and loans on it: the person paid (or got) them for
  /// the user, so they go through another account with a loan beside.
  final int paidByThem;

  /// Balance corrections: become write-offs.
  final int adjustments;

  /// A person already in People with the same name, whom it joins.
  final Person? joins;

  /// The person's balance afterwards (+ they owe the user).
  final Map<Currency, Money> after;

  /// Accounts [paidByThem] entries can go through (same currency).
  final List<Account> through;
  final ConvertBlock? block;

  bool get needsThrough => paidByThem > 0;
}

/// What moving a person to Accounts will do (DECISIONS #168).
class PersonToAccountPlan {
  const PersonToAccountPlan({
    required this.person,
    required this.loans,
    required this.writeOffs,
    required this.currency,
    required this.after,
    this.block,
  });

  final Person person;

  /// Loans with them: become transfers with the new account.
  final int loans;

  /// Write-offs and forgiven debts: become balance adjustments.
  final int writeOffs;
  final Currency currency;

  /// The new account's balance.
  final Money after;
  final ConvertBlock? block;
}

/// Turns an account into a person and back (DECISIONS #168), for data
/// brought from apps that keep people as accounts. Every entry is
/// rewritten in place (its id, receipts and tags stay), all in one
/// database transaction, after a backup on the phone.
@injectable
class AccountPersonConverter {
  AccountPersonConverter(
    this._db,
    this._accounts,
    this._people,
    this._recurring,
    BackupService backup,
  ) : _backupFirst = (() async => backup.saveOnDevice(await backup.create()));

  @visibleForTesting
  AccountPersonConverter.withBackup(
    this._db,
    this._accounts,
    this._people,
    this._recurring,
    this._backupFirst,
  );

  final AppDatabase _db;
  final AccountsRepository _accounts;
  final PeopleRepository _people;
  final RecurringRepository _recurring;
  final Future<void> Function() _backupFirst;

  $TransactionsTable get _t => _db.transactions;

  Future<List<TransactionRow>> _rows(Expression<bool> Function() where) =>
      (_db.select(_t)..where((_) => _t.deletedAt.isNull() & where())).get();

  Future<Map<String, String>> _currencies() async => {
    for (final a in await _db.select(_db.accounts).get()) a.id: a.currencyCode,
  };

  Future<bool> _usedByRules(bool Function(EntryTemplate t) uses) async =>
      (await _recurring.active()).any((r) => uses(r.template));

  // ── Account → person ────────────────────────────────────────────────

  Future<AccountToPersonPlan> planToPerson(String accountId) async {
    final a = (await _accounts.byId(accountId))!;
    final rows = await _rows(
      () => _t.accountId.equals(accountId) | _t.toAccountId.equals(accountId),
    );
    final currencyOf = await _currencies();
    final joins = await _personNamed(a.name);

    final after = <Currency, Money>{};
    void add(String code, int minor) {
      final c = Currency.of(code);
      after[c] = (after[c] ?? Money.zero(c)) + Money(minor, c);
    }

    if (joins != null) {
      for (final m in joins.balance.values) {
        add(m.currency.code, m.minor);
      }
    }
    add(a.currency.code, a.openingBalance.minor);
    var transfers = 0, paid = 0, adjustments = 0;
    for (final r in rows) {
      switch (r.type) {
        case TransactionType.transfer when r.accountId == accountId:
          // Into their hands from me: they paid it into X, I received.
          transfers++;
          add(currencyOf[r.toAccountId]!, -(r.toAmountMinor ?? r.amountMinor));
        case TransactionType.transfer:
          transfers++;
          add(r.currencyCode, r.amountMinor);
        case TransactionType.adjustment:
          adjustments++;
          add(r.currencyCode, r.amountMinor);
        case TransactionType.expense:
          paid++;
          add(r.currencyCode, -r.amountMinor);
        case TransactionType.income:
          paid++;
          add(r.currencyCode, r.amountMinor);
      }
    }
    final through = [
      for (final s in (await _accounts.watchOverview().first).accounts)
        if (s.account.id != accountId && s.account.currency == a.currency)
          s.account,
    ];
    final opening = joins?.person.opening;
    return AccountToPersonPlan(
      account: a,
      transfers: transfers,
      paidByThem: paid,
      adjustments: adjustments,
      joins: joins?.person,
      after: {
        for (final e in after.entries)
          if (!e.value.isZero) e.key: e.value,
      },
      through: through,
      block:
          await _usedByRules(
            (t) => t.accountId == accountId || t.toAccountId == accountId,
          )
          ? ConvertBlock.repeating
          : paid > 0 && through.isEmpty
          ? ConvertBlock.noThroughAccount
          // Joining someone whose starting balance is in another currency.
          : opening != null &&
                !opening.isZero &&
                !a.openingBalance.isZero &&
                opening.currency != a.currency
          ? ConvertBlock.currencies
          : null,
    );
  }

  Future<PersonSummary?> _personNamed(String name) async {
    for (final s in (await _people.watchOverview().first).people) {
      if (s.person.name.trim().toLowerCase() == name.trim().toLowerCase()) {
        return s;
      }
    }
    return null;
  }

  /// Moves [accountId] to People; [throughId] carries what the person
  /// paid or got for the user. Returns the person's id.
  Future<String> toPerson(String accountId, {String? throughId}) async {
    final plan = await planToPerson(accountId);
    if (plan.block != null) throw StateError('blocked: ${plan.block}');
    if (plan.needsThrough && throughId == null) {
      throw ArgumentError('needs an account to go through');
    }
    await _backupFirst();
    final a = plan.account;
    final currencyOf = await _currencies();
    return _db.transaction(() async {
      final personId =
          plan.joins?.id ?? await _db.peopleDao.create(name: a.name);
      if (!a.openingBalance.isZero) {
        final had = plan.joins?.opening?.minor ?? 0;
        await (_db.update(
          _db.people,
        )..where((p) => p.id.equals(personId))).write(
          PeopleCompanion(
            openingBalanceMinor: Value(had + a.openingBalance.minor),
            openingCurrency: Value(a.currency.code),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }
      final rows = await _rows(
        () => _t.accountId.equals(accountId) | _t.toAccountId.equals(accountId),
      );
      final dao = _db.transactionsDao;
      for (final r in rows) {
        switch (r.type) {
          case TransactionType.transfer when r.accountId == accountId:
            // Me → them, into X: X received it from them.
            await dao.edit(
              r.id,
              TransactionsCompanion(
                type: const Value(TransactionType.income),
                accountId: Value(r.toAccountId!),
                toAccountId: const Value(null),
                amountMinor: Value(r.toAmountMinor ?? r.amountMinor),
                currencyCode: Value(currencyOf[r.toAccountId]!),
                toAmountMinor: const Value(null),
                fxRateMicros: const Value(null),
                personId: Value(personId),
                categoryId: const Value(null),
              ),
            );
          case TransactionType.transfer:
            // X → them: I gave it to them from X.
            await dao.edit(
              r.id,
              TransactionsCompanion(
                type: const Value(TransactionType.expense),
                toAccountId: const Value(null),
                toAmountMinor: const Value(null),
                fxRateMicros: const Value(null),
                personId: Value(personId),
                categoryId: const Value(null),
              ),
            );
          case TransactionType.adjustment:
            // A correction of what they hold: a write-off the other way.
            await _db.writeOffsDao.create(
              WriteOffsCompanion.insert(
                personId: personId,
                amountMinor: -r.amountMinor,
                currencyCode: r.currencyCode,
                occurredAt: r.occurredAt,
                note: Value(r.note),
              ),
            );
            await dao.edit(
              r.id,
              TransactionsCompanion(deletedAt: Value(DateTime.now().toUtc())),
            );
          case TransactionType.expense || TransactionType.income:
            // They paid (or got) it for me: through [throughId], with the
            // loan that makes it so beside it.
            final paidOut = r.type == TransactionType.expense;
            final pair = r.personId != null && r.splitGroup == null
                ? newId()
                : null;
            await dao.edit(
              r.id,
              TransactionsCompanion(
                accountId: Value(throughId!),
                splitGroup: pair == null ? const Value.absent() : Value(pair),
              ),
            );
            await dao.add(
              TransactionsCompanion.insert(
                type: paidOut
                    ? TransactionType.income
                    : TransactionType.expense,
                amountMinor: r.amountMinor,
                currencyCode: r.currencyCode,
                accountId: throughId,
                personId: Value(personId),
                occurredAt: r.occurredAt,
                note: Value(r.note),
                splitGroup: Value(pair),
              ),
            );
        }
      }
      await _db.accountsDao.archive(accountId);
      return personId;
    });
  }

  // ── Person → account ────────────────────────────────────────────────

  Future<PersonToAccountPlan> planToAccount(
    String personId, {
    Currency? home,
  }) async {
    final p = (await _people.watchPerson(personId).first)!;
    final rows = await _rows(() => _t.personId.equals(personId));
    final offs = await (_db.select(
      _db.writeOffs,
    )..where((w) => w.personId.equals(personId) & w.deletedAt.isNull())).get();
    final codes = {
      for (final r in rows) r.currencyCode,
      for (final w in offs) w.currencyCode,
      if (p.opening case final o? when !o.isZero) o.currency.code,
    };
    final currency = codes.length == 1
        ? Currency.of(codes.single)
        : p.opening?.currency ?? home ?? Currency.pkr;
    var minor = p.opening?.currency == currency ? p.opening!.minor : 0;
    for (final r in rows) {
      minor += r.type == TransactionType.expense
          ? r.amountMinor
          : -r.amountMinor;
    }
    for (final w in offs) {
      minor -= w.amountMinor;
    }
    final taken = (await _accounts.watchOverview().first).accounts.any(
      (s) => s.account.name.trim().toLowerCase() == p.name.trim().toLowerCase(),
    );
    return PersonToAccountPlan(
      person: p,
      loans: rows.length,
      writeOffs: offs.length,
      currency: currency,
      after: Money(minor, currency),
      block: await _usedByRules((t) => t.personId == personId)
          ? ConvertBlock.repeating
          : codes.length > 1
          ? ConvertBlock.currencies
          : taken
          ? ConvertBlock.nameTaken
          : null,
    );
  }

  /// Moves [personId] to Accounts as a [type] account. Returns its id.
  Future<String> toAccount(String personId, AccountType type) async {
    final plan = await planToAccount(personId);
    if (plan.block != null) throw StateError('blocked: ${plan.block}');
    await _backupFirst();
    final p = plan.person;
    return _db.transaction(() async {
      final opening = p.opening;
      final accountId = await _db.accountsDao.create(
        name: p.name,
        type: type,
        currencyCode: plan.currency.code,
        openingBalanceMinor: opening?.currency == plan.currency
            ? opening!.minor
            : 0,
      );
      final dao = _db.transactionsDao;
      for (final r in await _rows(() => _t.personId.equals(personId))) {
        // A transfer between people loses its other half's meaning: both
        // sides become plain entries.
        if (r.splitGroup case final g?) {
          await (_db.update(_t)..where((t) => t.splitGroup.equals(g))).write(
            TransactionsCompanion(
              splitGroup: const Value(null),
              updatedAt: Value(DateTime.now().toUtc()),
            ),
          );
        }
        final gave = r.type == TransactionType.expense;
        await dao.edit(
          r.id,
          TransactionsCompanion(
            type: const Value(TransactionType.transfer),
            // I gave them: from X to them; they gave me: from them to X.
            accountId: Value(gave ? r.accountId : accountId),
            toAccountId: Value(gave ? accountId : r.accountId),
            personId: const Value(null),
            categoryId: const Value(null),
            splitGroup: const Value(null),
          ),
        );
      }
      final offs =
          await (_db.select(_db.writeOffs)..where(
                (w) => w.personId.equals(personId) & w.deletedAt.isNull(),
              ))
              .get();
      for (final w in offs) {
        await dao.add(
          TransactionsCompanion.insert(
            type: TransactionType.adjustment,
            amountMinor: -w.amountMinor,
            currencyCode: w.currencyCode,
            accountId: accountId,
            occurredAt: w.occurredAt,
            note: Value(w.note),
          ),
        );
        await _db.writeOffsDao.remove(w.id);
      }
      await _db.peopleDao.archive(personId);
      return accountId;
    });
  }
}

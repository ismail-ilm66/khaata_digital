import 'package:drift/drift.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/entity_ops.dart';
import '../../../core/db/tables.dart';
import '../../../core/db/ledger_sql.dart';
import '../../../core/money/fixed_point.dart';
import '../domain/entry_query.dart';
import '../domain/transaction_type.dart';

part 'transactions_dao.g.dart';

/// A transaction joined with what a list row needs to show it.
typedef EntryRows = ({
  TransactionRow tx,
  AccountRow from,
  AccountRow? to,
  CategoryRow? category,
  PersonRow? person,
});

@DriftAccessor(
  tables: [Transactions, Accounts, Categories, People, Tags, TransactionTags],
)
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.attachedDatabase);

  /// Inserts a transaction with its labels atomically; returns its id.
  Future<String> add(
    TransactionsCompanion entry, {
    Iterable<String> tags = const [],
    Iterable<String> events = const [],
  }) {
    return transaction(() async {
      final row = await into(transactions).insertReturning(entry);
      await _writeLabels(row.id, tags, events);
      return row.id;
    });
  }

  /// Applies [changes] and, when given, replaces the labels. Fields absent
  /// from [changes] — including `occurredAt` — keep their stored values.
  Future<void> edit(
    String id,
    TransactionsCompanion changes, {
    Iterable<String>? tags,
    Iterable<String>? events,
  }) {
    return transaction(() async {
      await (update(transactions)..where((t) => t.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(DateTime.now().toUtc())),
      );
      final labels = db.labelsDao;
      if (tags != null) await labels.setTags(id, await labels.tagIds(tags));
      if (events != null) {
        await labels.setEvents(id, await labels.eventIds(events));
      }
    });
  }

  /// Deletes the entry; a part of a split takes all its live parts with
  /// it, stamped with one time so [restore] brings back just those.
  Future<void> remove(String id) => transaction(() async {
    final group = (await byId(id))?.splitGroup;
    if (group == null) return softDelete(transactions, id);
    final now = DateTime.now().toUtc();
    await (update(
      transactions,
    )..where((t) => t.splitGroup.equals(group) & t.deletedAt.isNull())).write(
      TransactionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  /// Undoes [remove]: for a split, every part deleted with this one.
  Future<void> restore(String id) => transaction(() async {
    final row = await byId(id);
    final group = row?.splitGroup;
    final at = row?.deletedAt;
    if (group == null || at == null) return undelete(transactions, id);
    await (update(transactions)..where(
          (t) => t.splitGroup.equals(group) & t.deletedAt.equalsValue(at),
        ))
        .write(
          TransactionsCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
  });

  /// Live parts of [groups], oldest first: (group, id) — for "1 of 2".
  Future<List<({String group, String id, String? personName})>> splitParts(
    Iterable<String> groups,
  ) async {
    if (groups.isEmpty) return const [];
    final t = transactions;
    final q =
        select(t).join([leftOuterJoin(people, people.id.equalsExp(t.personId))])
          ..where(t.splitGroup.isIn(groups) & t.deletedAt.isNull())
          ..orderBy([OrderingTerm.asc(t.createdAt), OrderingTerm.asc(t.id)]);
    return [
      for (final r in await q.get())
        (
          group: r.readTable(t).splitGroup!,
          id: r.readTable(t).id,
          personName: r.readTableOrNull(people)?.name,
        ),
    ];
  }

  Future<TransactionRow?> byId(String id) =>
      (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Live transactions in [range], newest first.
  Stream<List<TransactionRow>> watchInRange(DateRange range) {
    return (select(transactions)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.occurredAt.isBiggerOrEqualValue(range.startMillis) &
                t.occurredAt.isSmallerThanValue(range.endMillis),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  /// Live entries matching the filters, newest first. Empty sets mean
  /// "any". [search] matches note, place, category, either account, tag
  /// names, or the exact amount when it parses as one.
  Selectable<EntryRows> queryEntries({
    Set<TransactionType> types = const {},
    Set<String> accountIds = const {},
    Set<String> categoryIds = const {},
    Set<String> tagNames = const {},
    Set<String> personIds = const {},
    bool excludeUdhaar = false,
    bool onlyUdhaar = false,
    String search = '',
    int? fromMillis,
    int? toMillis,
    String? id,
    String? splitGroup,
    int? limit,
    EntrySort sort = EntrySort.newest,
    String? sortCurrency,
  }) {
    final toAcc = alias(accounts, 'to_acc');
    final t = transactions;
    final q = select(t).join(_entryJoins(toAcc))
      ..where(
        _entryWhere(
          toAcc,
          types: types,
          accountIds: accountIds,
          categoryIds: categoryIds,
          tagNames: tagNames,
          personIds: personIds,
          excludeUdhaar: excludeUdhaar,
          onlyUdhaar: onlyUdhaar,
          search: search,
          fromMillis: fromMillis,
          toMillis: toMillis,
          id: id,
          splitGroup: splitGroup,
        ),
      );

    final size = FunctionCallExpression<int>('ABS', [t.amountMinor]);
    q.orderBy(switch (sort) {
      EntrySort.newest => [
        OrderingTerm.desc(t.occurredAt),
        OrderingTerm.desc(t.createdAt),
      ],
      EntrySort.oldest => [
        OrderingTerm.asc(t.occurredAt),
        OrderingTerm.asc(t.createdAt),
      ],
      // One currency at a time (the home one first): Rs 500 and $500
      // aren't comparable. Same amount: newest first.
      EntrySort.largest || EntrySort.smallest => [
        if (sortCurrency != null)
          OrderingTerm.desc(t.currencyCode.equals(sortCurrency)),
        OrderingTerm.asc(t.currencyCode),
        sort == EntrySort.largest
            ? OrderingTerm.desc(size)
            : OrderingTerm.asc(size),
        OrderingTerm.desc(t.occurredAt),
        OrderingTerm.desc(t.createdAt),
      ],
    });
    if (limit != null) q.limit(limit);

    return q.map(
      (r) => (
        tx: r.readTable(t),
        from: r.readTable(accounts),
        to: r.readTableOrNull(toAcc),
        category: r.readTableOrNull(categories),
        person: r.readTableOrNull(people),
      ),
    );
  }

  /// What a list row joins in: both accounts, the category, the person.
  /// [columns] false for aggregates, which read none of them.
  List<Join> _entryJoins($AccountsTable toAcc, {bool columns = true}) {
    final t = transactions;
    return [
      innerJoin(
        accounts,
        accounts.id.equalsExp(t.accountId),
        useColumns: columns,
      ),
      leftOuterJoin(
        toAcc,
        toAcc.id.equalsExp(t.toAccountId),
        useColumns: columns,
      ),
      leftOuterJoin(
        categories,
        categories.id.equalsExp(t.categoryId),
        useColumns: columns,
      ),
      leftOuterJoin(
        people,
        people.id.equalsExp(t.personId),
        useColumns: columns,
      ),
    ];
  }

  /// [queryEntries]' filters over [_entryJoins], so a list and its
  /// [entrySummary] always agree on what matches.
  Expression<bool> _entryWhere(
    $AccountsTable toAcc, {
    Set<TransactionType> types = const {},
    Set<String> accountIds = const {},
    Set<String> categoryIds = const {},
    Set<String> tagNames = const {},
    Set<String> personIds = const {},
    bool excludeUdhaar = false,
    bool onlyUdhaar = false,
    String search = '',
    int? fromMillis,
    int? toMillis,
    String? id,
    String? splitGroup,
  }) {
    final t = transactions;
    final conditions = [
      ..._filters(
        types: types,
        accountIds: accountIds,
        categoryIds: categoryIds,
        tagNames: tagNames,
        personIds: personIds,
        fromMillis: fromMillis,
        toMillis: toMillis,
      ),
      if (excludeUdhaar) t.personId.isNull(),
      if (onlyUdhaar) t.personId.isNotNull(),
      if (id != null) t.id.equals(id),
      if (splitGroup != null) t.splitGroup.equals(splitGroup),
    ];

    final needle = search.trim();
    if (needle.isNotEmpty) {
      final pattern = _containsPattern(needle);
      Expression<bool> like(Expression<String> e) =>
          e.like(pattern, escapeChar: _escape);
      final amount = FixedPoint.parse(needle, 2);
      conditions.add(
        like(t.note) |
            like(t.place) |
            like(accounts.name) |
            like(toAcc.name) |
            like(categories.name) |
            like(people.name) |
            _tagged(() => like(tags.name)) |
            (amount == null
                ? const Constant(false)
                : t.amountMinor.equals(amount.abs())),
      );
    }
    return conditions.reduce((a, b) => a & b);
  }

  /// How many entries match [queryEntries]' filters, with their sum per
  /// type and currency; [udhaar] apart, as it isn't income or spending.
  Selectable<
    ({TransactionType type, String currency, bool udhaar, int count, int total})
  >
  entrySummary({
    Set<TransactionType> types = const {},
    Set<String> accountIds = const {},
    Set<String> categoryIds = const {},
    Set<String> tagNames = const {},
    Set<String> personIds = const {},
    bool excludeUdhaar = false,
    bool onlyUdhaar = false,
    String search = '',
    int? fromMillis,
    int? toMillis,
  }) {
    final toAcc = alias(accounts, 'to_acc');
    final t = transactions;
    final udhaar = t.personId.isNotNull();
    final count = t.id.count();
    final total = t.amountMinor.sum();
    final q = selectOnly(t).join(_entryJoins(toAcc, columns: false))
      ..addColumns([t.type, t.currencyCode, udhaar, count, total])
      ..where(
        _entryWhere(
          toAcc,
          types: types,
          accountIds: accountIds,
          categoryIds: categoryIds,
          tagNames: tagNames,
          personIds: personIds,
          excludeUdhaar: excludeUdhaar,
          onlyUdhaar: onlyUdhaar,
          search: search,
          fromMillis: fromMillis,
          toMillis: toMillis,
        ),
      )
      ..groupBy([t.type, t.currencyCode, udhaar]);
    return q.map(
      (r) => (
        type: r.readWithConverter(t.type)!,
        currency: r.read(t.currencyCode)!,
        udhaar: r.read(udhaar)!,
        count: r.read(count) ?? 0,
        total: r.read(total) ?? 0,
      ),
    );
  }

  /// Entries whose tags match [match].
  Expression<bool> _tagged(Expression<bool> Function() match) => existsQuery(
    selectOnly(
        transactionTags,
      ).join([innerJoin(tags, tags.id.equalsExp(transactionTags.tagId))])
      ..addColumns([transactionTags.tagId])
      ..where(
        transactionTags.transactionId.equalsExp(transactions.id) & match(),
      ),
  );

  /// The filter conditions shared by the list and the report aggregates,
  /// so a filter means the same thing on every screen.
  List<Expression<bool>> _filters({
    Set<TransactionType> types = const {},
    Set<String> accountIds = const {},
    Set<String> categoryIds = const {},
    Set<String> tagNames = const {},
    Set<String> personIds = const {},
    int? fromMillis,
    int? toMillis,
  }) {
    final t = transactions;
    return [
      t.deletedAt.isNull(),
      if (types.isNotEmpty) t.type.isIn(types.map((e) => e.name)),
      if (accountIds.isNotEmpty)
        t.accountId.isIn(accountIds) | t.toAccountId.isIn(accountIds),
      if (categoryIds.isNotEmpty) t.categoryId.isIn(categoryIds),
      if (tagNames.isNotEmpty) _tagged(() => tags.name.isIn(tagNames)),
      if (personIds.isNotEmpty) t.personId.isIn(personIds),
      if (fromMillis != null) t.occurredAt.isBiggerOrEqualValue(fromMillis),
      if (toMillis != null) t.occurredAt.isSmallerThanValue(toMillis),
    ];
  }

  /// `YYYY-MM-DD` of an entry in the device's local time.
  static final _localDay = CustomExpression<String>(
    "strftime('%Y-%m-%d', \"transactions\".\"occurred_at\" / 1000, "
    "'unixepoch', 'localtime')",
  );

  /// Income and expense per local day, type and currency for the
  /// filtered entries (udhaar excluded: it isn't income or spending).
  Selectable<({String day, TransactionType type, String currency, int total})>
  dailyTotals({
    Set<TransactionType> types = const {},
    Set<String> accountIds = const {},
    Set<String> categoryIds = const {},
    Set<String> tagNames = const {},
    int? fromMillis,
    int? toMillis,
  }) {
    final t = transactions;
    final total = t.amountMinor.sum();
    final q = selectOnly(t)
      ..addColumns([_localDay, t.type, t.currencyCode, total])
      ..where(
        [
          ..._filters(
            types: types,
            accountIds: accountIds,
            categoryIds: categoryIds,
            tagNames: tagNames,
            fromMillis: fromMillis,
            toMillis: toMillis,
          ),
          t.type.isIn(['income', 'expense']),
          t.personId.isNull(),
        ].reduce((a, b) => a & b),
      )
      ..groupBy([_localDay, t.type, t.currencyCode]);
    return q.map(
      (r) => (
        day: r.read(_localDay)!,
        type: r.readWithConverter(t.type)!,
        currency: r.read(t.currencyCode)!,
        total: r.read(total) ?? 0,
      ),
    );
  }

  /// Income and expense per category (null = uncategorised), type and
  /// currency for the filtered entries, udhaar excluded.
  Selectable<
    ({String? categoryId, TransactionType type, String currency, int total})
  >
  categoryTotals({
    Set<TransactionType> types = const {},
    Set<String> accountIds = const {},
    Set<String> categoryIds = const {},
    Set<String> tagNames = const {},
    int? fromMillis,
    int? toMillis,
  }) {
    final t = transactions;
    final total = t.amountMinor.sum();
    final q = selectOnly(t)
      ..addColumns([t.categoryId, t.type, t.currencyCode, total])
      ..where(
        [
          ..._filters(
            types: types,
            accountIds: accountIds,
            categoryIds: categoryIds,
            tagNames: tagNames,
            fromMillis: fromMillis,
            toMillis: toMillis,
          ),
          t.type.isIn(['income', 'expense']),
          t.personId.isNull(),
        ].reduce((a, b) => a & b),
      )
      ..groupBy([t.categoryId, t.type, t.currencyCode]);
    return q.map(
      (r) => (
        categoryId: r.read(t.categoryId),
        type: r.readWithConverter(t.type)!,
        currency: r.read(t.currencyCode)!,
        total: r.read(total) ?? 0,
      ),
    );
  }

  /// For the balance trend: the summed opening balances, and the net
  /// change per local day, of active accounts in [currencyCode] — those in
  /// [accountIds], or else all counted in net worth.
  Selectable<({String? day, int delta})> balanceChanges(
    String currencyCode, {
    Set<String> accountIds = const {},
  }) {
    final ids = accountIds.toList();
    final accountFilter = ids.isEmpty
        ? 'a.exclude_from_total = 0'
        : 'a.id IN (${List.filled(ids.length, '?').join(', ')})';
    const day =
        "strftime('%Y-%m-%d', t.occurred_at / 1000, 'unixepoch', 'localtime')";
    final where =
        'a.currency_code = ? AND a.deleted_at IS NULL AND $accountFilter';
    final vars = [
      Variable.withString(currencyCode),
      for (final id in ids) Variable.withString(id),
    ];
    return customSelect(
      // Row with a NULL day = opening balances; then one row per day.
      'SELECT NULL AS day, COALESCE(SUM(a.opening_balance_minor), 0) AS delta '
      'FROM accounts a WHERE $where '
      'UNION ALL '
      'SELECT day, SUM(delta) AS delta FROM ('
      '  SELECT $day AS day, ${LedgerSql.sourceDelta} AS delta '
      '  FROM transactions t JOIN accounts a ON a.id = t.account_id '
      '  WHERE ${LedgerSql.live} AND $where '
      '  UNION ALL '
      '  SELECT $day AS day, ${LedgerSql.destinationCredit} AS delta '
      '  FROM transactions t JOIN accounts a ON a.id = t.to_account_id '
      '  WHERE ${LedgerSql.live} AND $where'
      ') GROUP BY day',
      variables: [...vars, ...vars, ...vars],
      readsFrom: {transactions, accounts},
    ).map(
      (r) => (day: r.readNullable<String>('day'), delta: r.read<int>('delta')),
    );
  }

  /// One account's entries, oldest first, each with its effect on the
  /// account (minor units, in its currency) and the balance after it,
  /// starting from the opening balance: the account's statement. Ties on
  /// the date go by when the entry was saved, as the list shows them.
  Selectable<({String id, DateTime occurredAt, int delta, int balance})>
  statement(String accountId) {
    final id = Variable.withString(accountId);
    return customSelect(
      'SELECT id, occurred_at, delta, '
      '(SELECT opening_balance_minor FROM accounts WHERE id = ?) + '
      'SUM(delta) OVER (ORDER BY occurred_at, created_at, id '
      'ROWS UNBOUNDED PRECEDING) AS balance FROM ('
      '  SELECT t.id, t.occurred_at, t.created_at, '
      '  ${LedgerSql.sourceDelta} AS delta FROM transactions t '
      '  WHERE ${LedgerSql.live} AND t.account_id = ? '
      '  UNION ALL '
      '  SELECT t.id, t.occurred_at, t.created_at, '
      '  ${LedgerSql.destinationCredit} AS delta FROM transactions t '
      '  WHERE ${LedgerSql.live} AND t.to_account_id = ?'
      ') ORDER BY occurred_at, created_at, id',
      variables: [id, id, id],
      readsFrom: {transactions, accounts},
    ).map(
      (r) => (
        id: r.read<String>('id'),
        occurredAt: DateTime.fromMillisecondsSinceEpoch(
          r.read<int>('occurred_at'),
          isUtc: true,
        ),
        delta: r.read<int>('delta'),
        balance: r.read<int>('balance'),
      ),
    );
  }

  /// When entries were saved from [since] on (not the date on them):
  /// reminders to add spending learn the user's habit from these.
  Selectable<DateTime> addedSince(DateTime since) => customSelect(
    'SELECT created_at FROM transactions '
    'WHERE deleted_at IS NULL AND created_at >= ?',
    variables: [Variable.withInt(since.millisecondsSinceEpoch)],
    readsFrom: {transactions},
  ).map((r) => DateTime.fromMillisecondsSinceEpoch(r.read<int>('created_at')));

  /// How many entries there are and when the newest was saved: changes
  /// whenever one is added, deleted or restored.
  Selectable<({int count, DateTime? last})> addedSummary() =>
      customSelect(
        'SELECT COUNT(*) AS n, MAX(created_at) AS b FROM transactions '
        'WHERE deleted_at IS NULL',
        readsFrom: {transactions},
      ).map((r) {
        final b = r.readNullable<int>('b');
        return (
          count: r.read<int>('n'),
          last: b == null ? null : DateTime.fromMillisecondsSinceEpoch(b),
        );
      });

  /// When the first and the last entry happened (UTC millis); both null
  /// with no entries.
  Selectable<({int? first, int? last})> span() =>
      customSelect(
        'SELECT MIN(occurred_at) AS a, MAX(occurred_at) AS b FROM transactions '
        'WHERE deleted_at IS NULL',
        readsFrom: {transactions},
      ).map(
        (r) =>
            (first: r.readNullable<int>('a'), last: r.readNullable<int>('b')),
      );

  /// Income and expense sums per currency in `[fromMillis, toMillis)`.
  Selectable<({TransactionType type, String currency, int total})> totals(
    int fromMillis,
    int toMillis,
  ) {
    return customSelect(
      'SELECT type, currency_code, SUM(amount_minor) AS total '
      'FROM transactions '
      "WHERE deleted_at IS NULL AND type IN ('income', 'expense') "
      // Udhaar (person-linked) moves balances but isn't income or spending.
      'AND person_id IS NULL '
      'AND occurred_at >= ? AND occurred_at < ? '
      'GROUP BY type, currency_code',
      variables: [Variable.withInt(fromMillis), Variable.withInt(toMillis)],
      readsFrom: {transactions},
    ).map(
      (r) => (
        type: TransactionType.values.byName(r.read<String>('type')),
        currency: r.read<String>('currency_code'),
        total: r.read<int>('total'),
      ),
    );
  }

  /// Expense totals per category (null = uncategorised) in one currency
  /// over `[fromMillis, toMillis)`, excluding udhaar.
  Selectable<({String? categoryId, int total})> spendingByCategory(
    int fromMillis,
    int toMillis,
    String currencyCode,
  ) {
    return customSelect(
      'SELECT category_id, SUM(amount_minor) AS total FROM transactions '
      "WHERE deleted_at IS NULL AND type = 'expense' AND person_id IS NULL "
      'AND currency_code = ? AND occurred_at >= ? AND occurred_at < ? '
      'GROUP BY category_id',
      variables: [
        Variable.withString(currencyCode),
        Variable.withInt(fromMillis),
        Variable.withInt(toMillis),
      ],
      readsFrom: {transactions},
    ).map(
      (r) => (
        categoryId: r.readNullable<String>('category_id'),
        total: r.read<int>('total'),
      ),
    );
  }

  /// Category ids ordered by use count across live entries.
  Future<List<String>> frequentCategoryIds(int limit) async {
    final rows = await customSelect(
      'SELECT category_id FROM transactions '
      'WHERE deleted_at IS NULL AND category_id IS NOT NULL '
      'GROUP BY category_id ORDER BY COUNT(*) DESC, MAX(occurred_at) DESC '
      'LIMIT ?',
      variables: [Variable.withInt(limit)],
      readsFrom: {transactions},
    ).get();
    return [for (final r in rows) r.read<String>('category_id')];
  }

  /// Account ids ordered by use count across live entries (a transfer
  /// counts for both its accounts).
  Selectable<String> frequentAccountIds() {
    return customSelect(
      'SELECT id FROM ('
      ' SELECT account_id AS id, occurred_at FROM transactions'
      ' WHERE deleted_at IS NULL'
      ' UNION ALL'
      ' SELECT to_account_id, occurred_at FROM transactions'
      ' WHERE deleted_at IS NULL AND to_account_id IS NOT NULL'
      ') GROUP BY id ORDER BY COUNT(*) DESC, MAX(occurred_at) DESC',
      readsFrom: {transactions},
    ).map((r) => r.read<String>('id'));
  }

  static const _escape = r'\';

  /// `%needle%` with LIKE wildcards in [needle] matched literally.
  static String _containsPattern(String needle) {
    final escaped = needle
        .replaceAll(_escape, '$_escape$_escape')
        .replaceAll('%', '$_escape%')
        .replaceAll('_', '${_escape}_');
    return '%$escaped%';
  }

  Future<void> _writeLabels(
    String id,
    Iterable<String> tags,
    Iterable<String> events,
  ) async {
    final labels = db.labelsDao;
    if (tags.isNotEmpty) await labels.setTags(id, await labels.tagIds(tags));
    if (events.isNotEmpty) {
      await labels.setEvents(id, await labels.eventIds(events));
    }
  }
}

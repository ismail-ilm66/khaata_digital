import '../../../core/money/currency.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/money/money.dart';
import '../../transactions/domain/transaction_type.dart';
import '../domain/exchange_record.dart';

/// The Hysab Kytab ACTIVITIES layout (spec 3.3), plus Kharcha extension
/// columns appended after it. Hysab Kytab ignores columns it doesn't know;
/// Kharcha uses them to re-import with nothing lost.
abstract final class HkColumns {
  static const type = 'Voucher Type';
  static const date = 'Voucher Date';
  static const amount = 'Voucher Amount';
  static const description = 'Description';
  static const category = 'Category Name';
  static const account = 'Account Name';
  static const tags = 'Tags';
  static const events = 'Events';
  static const place = 'Place';
  static const travelRate = 'Travel Currency Rate';
  static const travelSymbol = 'Travel Currency Symbol';
  static const travelAmount = 'Travel Currency Amount';
  static const travelLocation = 'Travel Location';
  static const travelDate = 'Travel Date';

  // Kharcha extensions.
  static const currency = 'Currency';
  static const time = 'Time';
  static const person = 'Person';
  static const kharchaType = 'Kharcha Type';
  static const kharchaId = 'Kharcha Id';

  static const hysabKytab = [
    type,
    date,
    amount,
    description,
    category,
    account,
    tags,
    events,
    place,
    travelRate,
    travelSymbol,
    travelAmount,
    travelLocation,
    travelDate,
  ];
  static const all = [
    ...hysabKytab,
    currency,
    time,
    person,
    kharchaType,
    kharchaId,
  ];

  static const noCategory = 'No Category';

  /// Where a row with no account name goes: Hysab Kytab's own name for
  /// entries without an account.
  static const noAccount = 'No Account';
  static const expense = 'Expense';
  static const income = 'Income';
  static const transfer = 'Transfer';
}

/// Writes [ExchangeRecord]s as Hysab Kytab rows and reads them back.
abstract final class HkSheet {
  // ── Writing ───────────────────────────────────────────────────────────

  /// Header + one row per record (two per transfer or udhaar entry, the
  /// way Hysab Kytab exports them: destination first, then source).
  static List<List<String>> write(Iterable<ExchangeRecord> records) => [
    HkColumns.all,
    for (final r in records) ..._rows(r),
  ];

  static List<List<String>> _rows(ExchangeRecord r) {
    String amt(Money m) => FixedPoint.format(m.minor, m.currency.decimals);
    List<String> row({
      required String type,
      required Money amount,
      required String account,
      String category = HkColumns.noCategory,
      String rate = '',
      String symbol = '',
      String foreign = '',
    }) => [
      type,
      _date(r.at),
      amt(amount),
      r.note,
      category,
      account,
      r.tags.join(', '),
      r.events.join(', '),
      r.place ?? '',
      rate,
      symbol,
      foreign,
      '',
      '',
      amount.currency.code,
      _time(r.at),
      r.person ?? '',
      r.type.name,
      r.id ?? '',
    ];

    // Udhaar: Hysab Kytab keeps people as accounts and moves money by
    // transfer, so write it that way, naming the person in [person].
    if (r.person != null) {
      final gave = r.type == TransactionType.expense;
      return [
        row(
          type: HkColumns.transfer,
          amount: r.amount,
          account: gave ? r.person! : r.account,
        ),
        row(
          type: HkColumns.transfer,
          amount: -r.amount,
          account: gave ? r.account : r.person!,
        ),
      ];
    }
    switch (r.type) {
      case TransactionType.transfer:
        final received = r.toAmount ?? r.amount;
        final cross = received.currency != r.amount.currency;
        return [
          row(
            type: HkColumns.transfer,
            amount: received,
            account: r.toAccount!,
          ),
          row(
            type: HkColumns.transfer,
            amount: -r.amount,
            account: r.account,
            rate: cross && r.fxRateMicros != null
                ? FixedPoint.format(r.fxRateMicros!, Money.rateScale)
                : '',
            symbol: cross ? received.currency.symbol : '',
            foreign: cross ? amt(received) : '',
          ),
        ];
      case TransactionType.expense:
        return [
          row(
            type: HkColumns.expense,
            amount: -r.amount,
            account: r.account,
            category: r.category ?? HkColumns.noCategory,
          ),
        ];
      case TransactionType.income:
        return [
          row(
            type: HkColumns.income,
            amount: r.amount,
            account: r.account,
            category: r.category ?? HkColumns.noCategory,
          ),
        ];
      case TransactionType.adjustment:
        return [
          row(
            type: r.amount.isNegative ? HkColumns.expense : HkColumns.income,
            amount: r.amount,
            account: r.account,
            category: r.category ?? HkColumns.noCategory,
          ),
        ];
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _date(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year}';
  static String _time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  // ── Reading ───────────────────────────────────────────────────────────

  /// Reads rows (first row = header). Accepts Hysab Kytab files (pairs
  /// transfers by date + opposite amounts, as its export interleaves them)
  /// and Kharcha files (pairs by Kharcha Id; restores currency, time,
  /// person and adjustments). [defaultCurrency] applies when a file has no
  /// Currency column.
  static ExchangeResult read(
    List<List<String>> rows, {
    Currency defaultCurrency = Currency.pkr,
  }) {
    final header = headerIndex(rows);
    if (header < 0) return const ExchangeResult([], []);
    final col = _Columns(rows[header]);
    final parsed = <_Row>[];
    final warnings = <ExchangeWarning>[];
    for (var i = header + 1; i < rows.length; i++) {
      final cells = rows[i];
      if (cells.every((c) => c.trim().isEmpty)) continue;
      if (_isSectionTitle(cells)) break;
      final row = _Row.parse(cells, col, i + 1, defaultCurrency);
      if (row == null) {
        warnings.add(
          ExchangeWarning(
            i + 1,
            ExchangeWarningKind.unreadableRow,
            cells.join(' | '),
          ),
        );
        continue;
      }
      // Hysab Kytab allows both; Kharcha can't store either as it stands.
      if (row.amount.isZero) {
        warnings.add(ExchangeWarning(i + 1, ExchangeWarningKind.zeroAmount));
        continue;
      }
      if (col.get(cells, HkColumns.account).isEmpty) {
        warnings.add(
          ExchangeWarning(
            i + 1,
            ExchangeWarningKind.noAccount,
            HkColumns.noAccount,
          ),
        );
      }
      parsed.add(row);
    }

    final records = <ExchangeRecord>[];
    final lines = <List<int>>[];
    final used = <int>{};
    // Transfer rows by day, in file order: the other half is searched for
    // across the whole day, as some exports aren't sorted by date (#205).
    final byDay = <String, List<int>>{};
    for (var i = 0; i < parsed.length; i++) {
      if (parsed[i].hkType == HkColumns.transfer) {
        (byDay[parsed[i].day] ??= []).add(i);
      }
    }
    for (var i = 0; i < parsed.length; i++) {
      if (used.contains(i)) continue;
      final r = parsed[i];
      if (r.hkType != HkColumns.transfer) {
        records.add(r.single());
        lines.add([r.line]);
        continue;
      }
      final j = _partner(parsed, i, used, byDay);
      if (j == null) {
        warnings.add(
          ExchangeWarning(
            r.line,
            ExchangeWarningKind.unpairedTransfer,
            r.account,
          ),
        );
        records.add(r.asAdjustment());
        lines.add([r.line]);
        continue;
      }
      used.add(j);
      records.add(_Row.pair(r, parsed[j]));
      lines.add([r.line, parsed[j].line]);
    }
    return ExchangeResult(records, warnings, lines: lines);
  }

  /// Where the column names are: the first of the opening rows that has
  /// Voucher Type, Date and Amount (or vch_type, vch_date and vch_amount,
  /// as Hysab Kytab's account-data export names them); -1 when none does. Newer Hysab Kytab
  /// exports put a title ("ACTIVITIES") above them (DECISIONS #189).
  static int headerIndex(List<List<String>> rows) {
    for (var i = 0; i < rows.length && i < 10; i++) {
      final names = rows[i].map(_Columns._norm).toSet();
      if ((names.contains('vouchertype') || names.contains('type')) &&
              names.contains('voucherdate') &&
              names.contains('voucheramount') ||
          names.containsAll(const ['vchtype', 'vchdate', 'vchamount'])) {
        return i;
      }
    }
    return -1;
  }

  /// A lone upper-case title ("CATEGORIES"): the next table, in a file
  /// that stacks them on one sheet.
  static bool _isSectionTitle(List<String> cells) {
    final filled = [
      for (final c in cells)
        if (c.trim().isNotEmpty) c.trim(),
    ];
    return filled.length == 1 &&
        RegExp(r'^[A-Z][A-Z &]+$').hasMatch(filled.single);
  }

  /// The row completing the transfer at [i]: same Kharcha Id if present;
  /// otherwise the nearest later unused transfer row on the same date with
  /// the opposite sign and equal size. Hysab Kytab writes them adjacently,
  /// but its newer exports aren't always in date order, so the whole day
  /// is searched, not just the rows that follow (#205).
  static int? _partner(
    List<_Row> rows,
    int i,
    Set<int> used,
    Map<String, List<int>> byDay,
  ) {
    final r = rows[i];
    if (r.id != null && r.id!.isNotEmpty) {
      for (var j = i + 1; j < rows.length; j++) {
        final o = rows[j];
        if (!used.contains(j) &&
            o.hkType == HkColumns.transfer &&
            o.id == r.id) {
          return j;
        }
      }
      return null;
    }
    for (final j in byDay[r.day] ?? const <int>[]) {
      if (j <= i || used.contains(j)) continue;
      final o = rows[j];
      final opposite = o.amount.isNegative != r.amount.isNegative;
      final sameSize =
          o.amount.minor.abs() == r.amount.minor.abs() ||
          o.amount.currency != r.amount.currency;
      if (opposite && sameSize) return j;
    }
    return null;
  }
}

class _Columns {
  _Columns(List<String> header) {
    for (var i = 0; i < header.length; i++) {
      _index[_norm(header[i])] = i;
    }
    // Other names for the same columns: some older Hysab Kytab exports
    // call it plain "Type"; newer ones use the rest (#189, #205).
    for (final (column, alias) in const [
      (HkColumns.type, 'Type'),
      (HkColumns.description, 'Voucher Desc'),
      (HkColumns.currency, 'Base Currency'),
      (HkColumns.travelAmount, 'Fc Amount'),
      (HkColumns.travelRate, 'Fc Rate'),
      (HkColumns.events, 'Event Name'),
      // Its account-data export ("consumer_…_selected.xlsx").
      (HkColumns.type, 'vch_type'),
      (HkColumns.date, 'vch_date'),
      (HkColumns.amount, 'vch_amount'),
      (HkColumns.description, 'vch_desc'),
      (HkColumns.currency, 'vch_currency'),
    ]) {
      if (_index[_norm(alias)] case final i?) {
        _index.putIfAbsent(_norm(column), () => i);
      }
    }
  }

  final Map<String, int> _index = {};

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

  String get(List<String> cells, String column) {
    final i = _index[_norm(column)] ?? -1;
    return i >= 0 && i < cells.length ? cells[i].trim() : '';
  }
}

class _Row {
  _Row({
    required this.line,
    required this.hkType,
    required this.day,
    required this.at,
    required this.amount,
    required this.account,
    required this.note,
    required this.category,
    required this.tags,
    required this.events,
    required this.place,
    required this.person,
    required this.kharchaType,
    required this.id,
    required this.fxRateMicros,
    required this.travel,
  });

  final int line;
  final String hkType;
  final String day;
  final DateTime at;

  /// Signed as in the file.
  final Money amount;
  final String account;
  final String note;
  final String? category;
  final List<String> tags;
  final List<String> events;
  final String? place;
  final String? person;
  final TransactionType? kharchaType;
  final String? id;
  final int? fxRateMicros;

  /// Hysab Kytab travel amount in its own currency ("100.0" + "\$").
  final Money? travel;

  static _Row? parse(
    List<String> cells,
    _Columns c,
    int line,
    Currency fallback,
  ) {
    String get(String col) => c.get(cells, col);
    // 20/12/2024, or 2024-12-20 00:24:52 in newer exports (#189).
    const clock = r'(?:[ T](\d{1,2}):(\d{2})(?::\d{2})?)?$';
    final raw = get(HkColumns.date);
    final dmy = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})' + clock).firstMatch(raw);
    final ymd = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})' + clock).firstMatch(raw);
    final date = dmy ?? ymd;
    String? part(int dmyGroup, int ymdGroup) =>
        dmy != null ? dmy.group(dmyGroup) : ymd?.group(ymdGroup);
    final dayText = part(1, 3), monthText = part(2, 2), yearText = part(3, 1);
    final currencyCode = get(HkColumns.currency);
    final currency = currencyCode.isEmpty
        ? fallback
        : Currency.of(currencyCode);
    final amount = Money.parse(get(HkColumns.amount), currency, round: true);
    final hkType = _type(get(HkColumns.type));
    if (date == null || amount == null || hkType == null) return null;

    final time = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(get(HkColumns.time));
    final hour = time?.group(1) ?? date.group(4);
    final minute = time?.group(2) ?? date.group(5);
    // Midday when no time is given, to dodge timezone drift (spec 3.3).
    final at = DateTime(
      int.parse(yearText!),
      int.parse(monthText!),
      int.parse(dayText!),
      hour == null ? 12 : int.parse(hour),
      minute == null ? 0 : int.parse(minute),
    );
    // Impossible dates (31/02) would roll over; treat them as unreadable.
    if (at.day != int.parse(dayText) || at.month != int.parse(monthText)) {
      return null;
    }

    // Hysab Kytab travel-currency fields on non-transfer rows describe a
    // foreign purchase; Kharcha keeps them in the note.
    var note = get(HkColumns.description);
    final travel = [
      if (get(HkColumns.travelSymbol).isNotEmpty &&
          !_isZero(get(HkColumns.travelAmount)))
        '${get(HkColumns.travelAmount)} ${get(HkColumns.travelSymbol)}',
      if (get(HkColumns.travelRate).isNotEmpty && hkType != HkColumns.transfer)
        '@ ${get(HkColumns.travelRate)}',
      if (get(HkColumns.travelLocation).isNotEmpty)
        get(HkColumns.travelLocation),
      if (get(HkColumns.travelDate).isNotEmpty) get(HkColumns.travelDate),
    ];
    if (travel.isNotEmpty && hkType != HkColumns.transfer) {
      note = [
        if (note.isNotEmpty) note,
        'Travel: ${travel.join(', ')}',
      ].join(' · ');
    }

    final category = get(HkColumns.category);
    final person = get(HkColumns.person);
    final id = get(HkColumns.kharchaId);
    return _Row(
      line: line,
      hkType: hkType,
      // The calendar day, for pairing transfers (rows may carry a time).
      day: '${at.year}-${at.month}-${at.day}',
      at: at,
      amount: amount,
      account: get(HkColumns.account).isEmpty
          ? HkColumns.noAccount
          : get(HkColumns.account),
      note: note,
      category:
          category.isEmpty ||
              category.toLowerCase() == HkColumns.noCategory.toLowerCase()
          ? null
          : category,
      tags: _split(get(HkColumns.tags)),
      events: _split(get(HkColumns.events)),
      place: get(HkColumns.place).isEmpty ? null : get(HkColumns.place),
      person: person.isEmpty ? null : person,
      kharchaType: TransactionType.values
          .asNameMap()[get(HkColumns.kharchaType)],
      id: id.isEmpty ? null : id,
      fxRateMicros: FixedPoint.parse(
        get(HkColumns.travelRate),
        Money.rateScale,
        round: true,
      ),
      travel: _travel(get(HkColumns.travelSymbol), get(HkColumns.travelAmount)),
    );
  }

  static Money? _travel(String symbol, String amount) {
    final currency = symbol.isEmpty ? null : Currency.fromSymbol(symbol);
    if (currency == null || _isZero(amount)) return null;
    return Money.parse(amount, currency, round: true)?.abs();
  }

  static bool _isZero(String s) =>
      (FixedPoint.parse(s, 6, round: true) ?? 0) == 0;

  static String? _type(String raw) => switch (raw.trim().toLowerCase()) {
    'expense' => HkColumns.expense,
    'income' => HkColumns.income,
    'transfer' => HkColumns.transfer,
    _ => null,
  };

  static List<String> _split(String raw) {
    final seen = <String>{};
    return [
      for (final t in raw.split(','))
        if (t.trim().isNotEmpty && seen.add(t.trim().toLowerCase())) t.trim(),
    ];
  }

  ExchangeRecord _record({
    required TransactionType type,
    required Money amount,
    required String account,
    String? toAccount,
    Money? toAmount,
    int? fx,
    String? person,
  }) => ExchangeRecord(
    id: id,
    type: type,
    at: at,
    amount: amount,
    account: account,
    toAccount: toAccount,
    toAmount: toAmount,
    fxRateMicros: fx,
    category: type == TransactionType.transfer || person != null
        ? null
        : category,
    person: person,
    note: note,
    place: place,
    tags: tags,
    events: events,
  );

  ExchangeRecord single() {
    if (kharchaType == TransactionType.adjustment) {
      return _record(
        type: TransactionType.adjustment,
        amount: amount,
        account: account,
      );
    }
    final income = hkType == HkColumns.income;
    return _record(
      type: income ? TransactionType.income : TransactionType.expense,
      amount: amount.abs(),
      account: account,
    );
  }

  /// An unpaired transfer row: money moved in or out of [account] alone.
  ExchangeRecord asAdjustment() => _record(
    type: TransactionType.adjustment,
    amount: amount,
    account: account,
  );

  /// Joins two transfer rows (either order) into one record.
  static ExchangeRecord pair(_Row a, _Row b) {
    final dest = a.amount.isNegative ? b : a;
    final src = a.amount.isNegative ? a : b;
    final person = src.person ?? dest.person;
    if (person != null) {
      // Udhaar: the person is the side named as an account.
      final gave = dest.account == person;
      return src._record(
        type: gave ? TransactionType.expense : TransactionType.income,
        amount: dest.amount.abs(),
        account: gave ? src.account : dest.account,
        person: person,
      );
    }
    // Cross-currency: a Kharcha file states each side's currency; a
    // Hysab Kytab file gives the received side as travel-currency fields.
    final travel = src.travel ?? dest.travel;
    final toAmount = dest.amount.currency != src.amount.currency
        ? dest.amount.abs()
        : travel != null && travel.currency != src.amount.currency
        ? travel
        : null;
    return src._record(
      type: TransactionType.transfer,
      amount: src.amount.abs(),
      account: src.account,
      toAccount: dest.account,
      toAmount: toAmount,
      fx: toAmount == null ? null : src.fxRateMicros ?? dest.fxRateMicros,
    );
  }
}

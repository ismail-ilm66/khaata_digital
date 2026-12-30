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

  /// The tag on rows Hysab Kytab exported without a date, when the
  /// reader isn't given one in the user's language (#209).
  static const noDateTag = 'Date missing';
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
  ///
  /// Some Hysab Kytab exports leave the date blank on some rows while the
  /// rest of the row is there (#209). Those rows are kept, on the day of
  /// the dated row above (the file is in date order; the first dated row
  /// below for rows at the top), tagged [noDateTag] so they're easy to
  /// find, since dropping them leaves every balance wrong.
  static ExchangeResult read(
    List<List<String>> rows, {
    Currency defaultCurrency = Currency.pkr,
    String noDateTag = HkColumns.noDateTag,
  }) {
    final header = headerIndex(rows);
    if (header < 0) return const ExchangeResult([], []);
    final col = _Columns(rows[header]);
    final parsed = <_Row>[];
    final warnings = <ExchangeWarning>[];
    final end = _end(rows, header);
    final borrowed = _borrowedDays(rows, col, header, end);
    for (var i = header + 1; i < end; i++) {
      final cells = rows[i];
      if (cells.every((c) => c.trim().isEmpty)) continue;
      final undated = col.get(cells, HkColumns.date).isEmpty;
      final row = _Row.parse(
        cells,
        col,
        i + 1,
        defaultCurrency,
        day: undated ? borrowed[i] : null,
        tag: undated ? noDateTag : null,
      );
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
      if (undated) {
        warnings.add(
          ExchangeWarning(i + 1, ExchangeWarningKind.noDate, noDateTag),
        );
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
    final undated = <int>[];
    for (var i = 0; i < parsed.length; i++) {
      if (parsed[i].hkType == HkColumns.transfer) {
        (byDay[parsed[i].day] ??= []).add(i);
        if (parsed[i].undated) undated.add(i);
      }
    }
    // Every account the file names, for a transfer written as one row.
    final accounts = _accountNames(parsed);
    for (var i = 0; i < parsed.length; i++) {
      if (used.contains(i)) continue;
      final r = parsed[i];
      if (r.hkType != HkColumns.transfer) {
        records.add(r.single());
        lines.add([r.line]);
        continue;
      }
      final j = _partner(parsed, i, used, byDay, undated);
      // Older exports write a transfer as one row (#227), naming the
      // other account in its category or description.
      final other = j == null ? _otherAccount(r, accounts) : null;
      if (other != null) {
        records.add(r.oneRowTransfer(other));
        lines.add([r.line]);
        continue;
      }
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

  /// Account names in the file, by their lower-case form.
  static Map<String, String> _accountNames(List<_Row> rows) => {
    for (final r in rows)
      if (r.account != HkColumns.noAccount)
        r.account.trim().toLowerCase(): r.account,
  };

  /// The other account a lone transfer row names: its category, or its
  /// whole description, when that is another account in the file.
  static String? _otherAccount(_Row r, Map<String, String> accounts) {
    for (final cell in [r.category, r.description]) {
      final other = accounts[cell?.trim().toLowerCase()];
      if (other != null && other != r.account) return other;
    }
    return null;
  }

  /// What unpaired transfer rows carry beside their own account (#227),
  /// for the report: how many have a category, a description, and either
  /// naming an account in the file (counts only).
  static ({int category, int description, int named}) unpairedCells(
    List<List<String>> rows,
    Iterable<int> lines,
  ) {
    var category = 0, description = 0, named = 0;
    final header = headerIndex(rows);
    if (header < 0) return (category: 0, description: 0, named: 0);
    final col = _Columns(rows[header]);
    final end = _end(rows, header);
    final accounts = <String>{
      for (var i = header + 1; i < end; i++)
        col.get(rows[i], HkColumns.account).trim().toLowerCase(),
    }..remove('');
    for (final l in lines) {
      final i = l - 1;
      if (i <= header || i >= end) continue;
      final cat = col.get(rows[i], HkColumns.category).trim();
      final note = col.get(rows[i], HkColumns.description).trim();
      final realCat =
          cat.isNotEmpty &&
          cat.toLowerCase() != HkColumns.noCategory.toLowerCase();
      if (realCat) category++;
      if (note.isNotEmpty) description++;
      if (accounts.contains(cat.toLowerCase()) ||
          accounts.contains(note.toLowerCase())) {
        named++;
      }
    }
    return (category: category, description: description, named: named);
  }

  /// Where this table ends: at the next table's title, or the last row.
  static int _end(List<List<String>> rows, int header) {
    for (var i = header + 1; i < rows.length; i++) {
      if (_isSectionTitle(rows[i])) return i;
    }
    return rows.length;
  }

  /// For each row with a blank date, the day it takes: the dated row's
  /// above it, or the first dated row's below for rows at the top. Empty
  /// when no row has a date.
  static Map<int, _Day> _borrowedDays(
    List<List<String>> rows,
    _Columns col,
    int header,
    int end,
  ) {
    final out = <int, _Day>{};
    final waiting = <int>[];
    _Day? last;
    for (var i = header + 1; i < end; i++) {
      final raw = col.get(rows[i], HkColumns.date);
      if (raw.isEmpty) {
        if (rows[i].every((c) => c.trim().isEmpty)) continue;
        if (last != null) {
          out[i] = last;
        } else {
          waiting.add(i);
        }
        continue;
      }
      final day = _Day.parse(raw);
      if (day == null) continue;
      last = _Day(day.year, day.month, day.day);
      for (final w in waiting) {
        out[w] = last;
      }
      waiting.clear();
    }
    return out;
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

  /// Row [line]'s (1-based) type, date and amount cells, as [read] sees
  /// them; null when [rows] has no header or no such row.
  static ({String type, String date, String amount})? keyCells(
    List<List<String>> rows,
    int line,
  ) {
    final header = headerIndex(rows);
    if (header < 0 || line <= header + 1 || line > rows.length) return null;
    final col = _Columns(rows[header]);
    final cells = rows[line - 1];
    return (
      type: col.get(cells, HkColumns.type),
      date: col.get(cells, HkColumns.date),
      amount: col.get(cells, HkColumns.amount),
    );
  }

  /// Why the transfer rows at [lines] (1-based) found no other half, as
  /// counts with nothing personal in them, for the import report (#223):
  /// no other transfer that day ([alone]); another unpaired one the same
  /// size and sign ([twin]: both halves written as money in, or both
  /// out); only
  /// unpaired ones of another size ([size]); or the day's halves all
  /// paired already ([taken]).
  static ({int alone, int twin, int size, int taken}) unpairedReasons(
    List<List<String>> rows,
    Iterable<int> lines,
  ) {
    var alone = 0, twin = 0, size = 0, taken = 0;
    final header = headerIndex(rows);
    if (header < 0) return (alone: 0, twin: 0, size: 0, taken: 0);
    final col = _Columns(rows[header]);
    final end = _end(rows, header);
    String day(int i) => col.get(rows[i], HkColumns.date).split(' ').first;
    // Whole minor units; the currency doesn't matter for comparing.
    int amount(int i) =>
        Money.parse(
          col.get(rows[i], HkColumns.amount),
          Currency.pkr,
          round: true,
        )?.minor ??
        0;
    final byDay = <String, List<int>>{};
    for (var i = header + 1; i < end; i++) {
      if (_Row._type(col.get(rows[i], HkColumns.type)) == HkColumns.transfer) {
        (byDay[day(i)] ??= []).add(i);
      }
    }
    final unpaired = {for (final l in lines) l - 1};
    for (final u in unpaired) {
      if (u <= header || u >= end) continue;
      final a = amount(u);
      final others = [
        for (final j in byDay[day(u)] ?? const <int>[])
          if (j != u) j,
      ];
      if (others.isEmpty) {
        alone++;
      } else if (others.any(
        (j) =>
            unpaired.contains(j) &&
            amount(j) == a &&
            amount(j).isNegative == a.isNegative,
      )) {
        twin++;
      } else if (others.any(
        (j) => unpaired.contains(j) && amount(j).isNegative != a.isNegative,
      )) {
        size++;
      } else {
        taken++;
      }
    }
    return (alone: alone, twin: twin, size: size, taken: taken);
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
  ///
  /// A half with no date of its own may have been given a different day
  /// from its other half, so it also pairs with the next undated half
  /// ([undated]) whatever its day (#209).
  static int? _partner(
    List<_Row> rows,
    int i,
    Set<int> used,
    Map<String, List<int>> byDay,
    List<int> undated,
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
    bool matches(int j) {
      if (j <= i || used.contains(j)) return false;
      final o = rows[j];
      final opposite = o.amount.isNegative != r.amount.isNegative;
      final sameSize =
          o.amount.minor.abs() == r.amount.minor.abs() ||
          o.amount.currency != r.amount.currency;
      return opposite && sameSize;
    }

    for (final j in byDay[r.day] ?? const <int>[]) {
      if (matches(j)) return j;
    }
    if (r.undated) {
      for (final j in undated) {
        if (matches(j)) return j;
      }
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

/// A date cell: 20/12/2024, or 2024-12-20 00:24:52 in newer exports
/// (#189), or 20 Dec 2024 in some rows of the account-data export (#223),
/// with the time when it has one.
class _Day {
  const _Day(this.year, this.month, this.day, {this.hour, this.minute});

  final int year, month, day;
  final int? hour, minute;

  static final _dmy = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})' + _clock);
  static final _ymd = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})' + _clock);
  static const _clock = r'(?:[ T](\d{1,2}):(\d{2})(?::\d{2})?)?$';
  static final _named = RegExp(
    r'^(\d{1,2})[ -]([A-Za-z]{3})[A-Za-z]*\.?[ -](\d{4})' + _clock,
  );
  static const _months = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];

  /// 20 Dec 2024, 20-Dec-2024, 20 December 2024.
  static _Day? _parseNamed(String raw) {
    final m = _named.firstMatch(raw);
    if (m == null) return null;
    final month = _months.indexOf(m.group(2)!.toLowerCase()) + 1;
    if (month == 0) return null;
    return _checked(
      _Day(
        int.parse(m.group(3)!),
        month,
        int.parse(m.group(1)!),
        hour: m.group(4) == null ? null : int.parse(m.group(4)!),
        minute: m.group(5) == null ? null : int.parse(m.group(5)!),
      ),
    );
  }

  /// The account-data export's vch_year, vch_month and vch_day columns,
  /// for a date cell nothing else reads (#223).
  static _Day? fromParts(String Function(String) get) {
    final y = int.tryParse(get('vch_year'));
    final m = int.tryParse(get('vch_month'));
    final d = int.tryParse(get('vch_day'));
    if (y == null || m == null || d == null || m < 1 || m > 12 || d < 1) {
      return null;
    }
    return _checked(_Day(y, m, d));
  }

  /// [d], or null when it doesn't exist (31/02 would roll over).
  static _Day? _checked(_Day d) {
    final check = DateTime(d.year, d.month, d.day);
    return check.day == d.day && check.month == d.month ? d : null;
  }

  /// Null for anything else, and for impossible dates (31/02), which
  /// would roll over.
  static _Day? parse(String raw) {
    final dmy = _dmy.firstMatch(raw);
    final ymd = dmy == null ? _ymd.firstMatch(raw) : null;
    final m = dmy ?? ymd;
    if (m == null) return _parseNamed(raw.trim());
    int at(int dmyGroup, int ymdGroup) =>
        int.parse(m.group(dmy != null ? dmyGroup : ymdGroup)!);
    final d = _Day(
      at(3, 1),
      at(2, 2),
      at(1, 3),
      hour: m.group(4) == null ? null : int.parse(m.group(4)!),
      minute: m.group(5) == null ? null : int.parse(m.group(5)!),
    );
    return _checked(d);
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
    required this.description,
    required this.category,
    required this.tags,
    required this.events,
    required this.place,
    required this.person,
    required this.kharchaType,
    required this.id,
    required this.fxRateMicros,
    required this.travel,
    required this.undated,
  });

  final int line;
  final String hkType;
  final String day;
  final DateTime at;

  /// Signed as in the file.
  final Money amount;
  final String account;
  final String note;

  /// The description cell as written (the note may add travel details).
  final String description;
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

  /// Its date cell was blank, and it took a neighbour's day (#209).
  final bool undated;

  /// [day]: the day to use when the date cell is blank (#209), with [tag]
  /// added to the row's tags.
  static _Row? parse(
    List<String> cells,
    _Columns c,
    int line,
    Currency fallback, {
    _Day? day,
    String? tag,
  }) {
    String get(String col) => c.get(cells, col);
    final date = day ?? _Day.parse(get(HkColumns.date)) ?? _Day.fromParts(get);
    final currencyCode = get(HkColumns.currency);
    final currency = currencyCode.isEmpty
        ? fallback
        : Currency.of(currencyCode);
    final amount = Money.parse(get(HkColumns.amount), currency, round: true);
    final hkType = _type(get(HkColumns.type));
    if (date == null || amount == null || hkType == null) return null;

    final time = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(get(HkColumns.time));
    final hour = time != null ? int.parse(time.group(1)!) : date.hour;
    final minute = time != null ? int.parse(time.group(2)!) : date.minute;
    // Midday when no time is given, to dodge timezone drift (spec 3.3).
    final at = DateTime(
      date.year,
      date.month,
      date.day,
      hour ?? 12,
      minute ?? 0,
    );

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
      description: get(HkColumns.description),
      category:
          category.isEmpty ||
              category.toLowerCase() == HkColumns.noCategory.toLowerCase()
          ? null
          : category,
      tags: [
        ..._split(get(HkColumns.tags)),
        if (tag != null && tag.isNotEmpty) tag,
      ],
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
      undated: day != null,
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

  /// A transfer written as one row (#227): money out of [account] to
  /// [other] when negative, into [account] from [other] when positive.
  ExchangeRecord oneRowTransfer(String other) => _record(
    type: TransactionType.transfer,
    amount: amount.abs(),
    account: amount.isNegative ? account : other,
    toAccount: amount.isNegative ? other : account,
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

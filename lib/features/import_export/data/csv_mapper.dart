import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../transactions/domain/transaction_type.dart';
import '../domain/exchange_record.dart';
import 'hk_sheet.dart';
import '../domain/import_plan.dart';

/// Reads any CSV through a user-confirmed [CsvMapping] (spec 3.1 #10:
/// "generic CSV import with column mapper").
abstract final class CsvMapper {
  /// A first guess from the header's words; null when no date or amount
  /// column can be found.
  static CsvMapping? guess(List<String> header) {
    int? find(List<String> words) {
      for (var i = 0; i < header.length; i++) {
        final h = header[i].toLowerCase();
        if (words.any(h.contains)) return i;
      }
      return null;
    }

    final date = find(['date', 'day', 'time']);
    final amount = find(['amount', 'value', 'sum', 'price', 'total']);
    if (date == null || amount == null) return null;
    return CsvMapping(
      date: date,
      amount: amount,
      // "Income/Expense" is Money Manager's (#205).
      type: find(['type', 'kind', 'debit/credit', 'dr/cr', 'income/expense']),
      account: find(['account', 'wallet', 'bank']),
      category: find(['category', 'group']),
      note: find(['note', 'description', 'memo', 'details', 'narration']),
      tags: find(['tag', 'label']),
      dateOrder: _guessOrder(header.length > date ? header[date] : ''),
    );
  }

  static DateOrder _guessOrder(String header) =>
      header.toLowerCase().contains('mm/dd') ? DateOrder.mdy : DateOrder.dmy;

  /// Records from [rows] (first row = header). Rows with no readable date
  /// or amount become warnings, like the Hysab Kytab reader's.
  static ExchangeResult read(
    List<List<String>> rows,
    CsvMapping m, {
    required Currency currency,
  }) {
    final records = <ExchangeRecord>[];
    final lines = <List<int>>[];
    final warnings = <ExchangeWarning>[];
    String cell(List<String> r, int? i) =>
        i != null && i < r.length ? r[i].trim() : '';

    for (var i = 1; i < rows.length; i++) {
      final r = rows[i];
      if (r.every((c) => c.trim().isEmpty)) continue;
      final at = parseDate(cell(r, m.date), m.dateOrder);
      final signed = Money.parse(
        cleanAmount(cell(r, m.amount)),
        currency,
        round: true,
      );
      final type = _type(cell(r, m.type), signed);
      if (at == null || signed == null) {
        warnings.add(
          ExchangeWarning(
            i + 1,
            ExchangeWarningKind.unreadableRow,
            r.join(' | '),
          ),
        );
        continue;
      }
      // Said as what it is, like the Hysab Kytab reader: one user tried a
      // file 8 times over "1 row couldn't be read" that was an amount of 0
      // (#209).
      if (signed.isZero) {
        warnings.add(ExchangeWarning(i + 1, ExchangeWarningKind.zeroAmount));
        continue;
      }
      var account = cell(r, m.account).isEmpty
          ? m.defaultAccount
          : cell(r, m.account);
      if (account.isEmpty) {
        account = HkColumns.noAccount;
        warnings.add(
          ExchangeWarning(i + 1, ExchangeWarningKind.noAccount, account),
        );
      }
      final category = cell(r, m.category);
      records.add(
        ExchangeRecord(
          type: type,
          at: at,
          amount: signed.abs(),
          account: account,
          category: category.isEmpty ? null : category,
          note: cell(r, m.note),
          tags: [
            for (final t in cell(r, m.tags).split(','))
              if (t.trim().isNotEmpty) t.trim(),
          ],
        ),
      );
      lines.add([i + 1]);
    }
    return ExchangeResult(records, warnings, lines: lines);
  }

  static TransactionType _type(String word, Money? signed) {
    final w = word.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    // Money Manager writes "Exp." and "Transfer-Out" / "Transfer-In", with
    // every amount positive (#205): each half moves its own account.
    if (const ['income', 'credit', 'cr', 'in', 'deposit'].contains(w) ||
        w.startsWith('income') ||
        w == 'transferin') {
      return TransactionType.income;
    }
    if (const ['expense', 'debit', 'dr', 'out', 'withdrawal'].contains(w) ||
        w.startsWith('exp') ||
        w == 'transferout') {
      return TransactionType.expense;
    }
    return signed != null && signed.isNegative
        ? TransactionType.expense
        : TransactionType.income;
  }

  /// "Rs. 1,500", "PKR 1,500.00", "(1,500)", "1,500-" → "1500", "-1500"
  /// (#198): currency words and symbols go, brackets or a trailing minus
  /// mean negative.
  static String cleanAmount(String raw) {
    var t = raw.trim();
    var negative = false;
    if (t.startsWith('(') && t.endsWith(')')) {
      negative = true;
      t = t.substring(1, t.length - 1);
    }
    if (t.endsWith('-')) {
      negative = true;
      t = t.substring(0, t.length - 1);
    }
    // Words like "Rs." or "PKR", then symbols, spaces and commas.
    t = t
        .replaceAll(RegExp(r'[A-Za-z]+\.?'), '')
        .replaceAll(RegExp(r'[^\d.\-+]'), '');
    if (t.startsWith('-')) {
      negative = true;
      t = t.substring(1);
    } else if (t.startsWith('+')) {
      t = t.substring(1);
    }
    if (t.isEmpty) return '';
    return negative ? '-$t' : t;
  }

  static const _months = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, //
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  };

  /// "25/08/2025", "08-25-2025", "2025-08-25", "25-Aug-2025",
  /// "25 August 2025", "Aug 25, 2025", optionally with "14:30" or
  /// "2:30 PM". Midday when no time is given (spec 3.3). Null for
  /// impossible dates.
  static DateTime? parseDate(String raw, DateOrder order) {
    final text = raw.trim();
    const clock = r'(?:[ T,]+(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp][Mm])?)?';
    int y, mo, d;
    Match? time;
    final numeric = RegExp(
      r'^(\d{1,4})[/\-.](\d{1,2})[/\-.](\d{1,4})' + clock,
    ).firstMatch(text);
    final dayMonth = RegExp(
      r'^(\d{1,2})[\s\-/.]+([A-Za-z]{3,9})\.?[\s\-/.,]+(\d{2,4})' + clock,
    ).firstMatch(text);
    final monthDay = RegExp(
      r'^([A-Za-z]{3,9})\.?\s+(\d{1,2})(?:st|nd|rd|th)?,?\s+(\d{2,4})' + clock,
    ).firstMatch(text);
    if (numeric != null) {
      final a = int.parse(numeric.group(1)!);
      final b = int.parse(numeric.group(2)!);
      final c = int.parse(numeric.group(3)!);
      (y, mo, d) = switch (order) {
        _ when numeric.group(1)!.length == 4 => (a, b, c),
        DateOrder.ymd => (a, b, c),
        DateOrder.dmy => (c, b, a),
        DateOrder.mdy => (c, a, b),
      };
      time = numeric;
    } else if (dayMonth != null || monthDay != null) {
      final m = (dayMonth ?? monthDay)!;
      final month =
          _months[m
              .group(dayMonth != null ? 2 : 1)!
              .substring(0, 3)
              .toLowerCase()];
      if (month == null) return null;
      mo = month;
      d = int.parse(m.group(dayMonth != null ? 1 : 2)!);
      y = int.parse(m.group(3)!);
      time = m;
    } else {
      return null;
    }
    final year = y < 100 ? 2000 + y : y;
    var h = time.group(4) == null ? 12 : int.parse(time.group(4)!);
    final min = time.group(5) == null ? 0 : int.parse(time.group(5)!);
    final half = time.group(6)?.toLowerCase();
    if (half == 'pm' && h < 12) h += 12;
    if (half == 'am' && h == 12) h = 0;
    final at = DateTime(year, mo, d, h, min);
    // Reject rollovers such as 31/02.
    if (at.year != year || at.month != mo || at.day != d) return null;
    return at;
  }
}

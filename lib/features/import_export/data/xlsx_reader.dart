import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// A plain `.xlsx` reader: only cell values, as text (#198). The `excel`
/// package refuses some files other tools write (styles it doesn't know,
/// no styles at all); this one ignores everything but the values, so it
/// is the fallback when that fails.
///
/// Dates come out as `2024-12-20` (or `2024-12-20 14:30:00` with a time),
/// which both importers read; numbers without float noise.
abstract final class XlsxReader {
  static List<({String name, List<List<String>> rows})> read(Archive zip) {
    XmlDocument? doc(String path) {
      final f = zip.findFile(path);
      if (f == null) return null;
      return XmlDocument.parse(
        utf8.decode(f.content as List<int>, allowMalformed: true),
      );
    }

    final book = doc('xl/workbook.xml');
    if (book == null) throw const FormatException('No workbook in .xlsx');
    final base1904 = book
        .findAllElements('workbookPr')
        .any(
          (e) =>
              e.getAttribute('date1904') == '1' ||
              e.getAttribute('date1904') == 'true',
        );

    // r:id → sheet path.
    final rels = <String, String>{};
    for (final r
        in doc('xl/_rels/workbook.xml.rels')?.findAllElements('Relationship') ??
            const <XmlElement>[]) {
      final target = r.getAttribute('Target') ?? '';
      rels[r.getAttribute('Id') ?? ''] = target.startsWith('/')
          ? target.substring(1)
          : 'xl/$target';
    }

    final shared = [
      for (final si
          in doc('xl/sharedStrings.xml')?.findAllElements('si') ??
              const <XmlElement>[])
        _text(si),
    ];
    final dateStyles = _dateStyles(doc('xl/styles.xml'));

    final sheets = <({String name, List<List<String>> rows})>[];
    var index = 0;
    for (final s in book.findAllElements('sheet')) {
      index++;
      final id = s.attributes
          .firstWhere(
            (a) => a.name.local == 'id',
            orElse: () => XmlAttribute(XmlName('id'), ''),
          )
          .value;
      final path = rels[id] ?? 'xl/worksheets/sheet$index.xml';
      final sheet = doc(path);
      if (sheet == null) continue;
      sheets.add((
        name: s.getAttribute('name') ?? 'Sheet$index',
        rows: _rows(sheet, shared, dateStyles, base1904),
      ));
    }
    if (sheets.isEmpty) throw const FormatException('No sheets in .xlsx');
    return sheets;
  }

  static List<List<String>> _rows(
    XmlDocument sheet,
    List<String> shared,
    Set<int> dateStyles,
    bool base1904,
  ) {
    final rows = <List<String>>[];
    for (final row in sheet.findAllElements('row')) {
      final r = int.tryParse(row.getAttribute('r') ?? '') ?? rows.length + 1;
      while (rows.length < r - 1) {
        rows.add(const []);
      }
      final cells = <String>[];
      for (final c in row.findElements('c')) {
        final col = _column(c.getAttribute('r')) ?? cells.length;
        while (cells.length < col) {
          cells.add('');
        }
        cells.add(_value(c, shared, dateStyles, base1904).trim());
      }
      rows.add(cells);
    }
    return rows;
  }

  static String _value(
    XmlElement c,
    List<String> shared,
    Set<int> dateStyles,
    bool base1904,
  ) {
    final v = c.getElement('v')?.innerText ?? '';
    switch (c.getAttribute('t')) {
      case 's':
        final i = int.tryParse(v);
        return i != null && i < shared.length ? shared[i] : '';
      case 'inlineStr':
        final inline = c.getElement('is');
        return inline == null ? '' : _text(inline);
      case 'b':
        return v == '1' ? 'TRUE' : 'FALSE';
      case 'str' || 'e' || 'd':
        return v;
    }
    final n = num.tryParse(v);
    if (n == null) return v;
    final style = int.tryParse(c.getAttribute('s') ?? '');
    if (style != null && dateStyles.contains(style)) return date(n, base1904);
    return number(n);
  }

  /// Text of a shared or inline string, rich-text runs joined.
  static String _text(XmlElement e) =>
      e.findAllElements('t').map((t) => t.innerText).join();

  /// "B12" → 1 (zero-based column).
  static int? _column(String? ref) {
    if (ref == null) return null;
    var col = 0;
    for (final ch in ref.codeUnits) {
      if (ch < 65 || ch > 90) break;
      col = col * 26 + ch - 64;
    }
    return col == 0 ? null : col - 1;
  }

  /// Cell styles (cellXfs indexes) whose number format is a date.
  static Set<int> _dateStyles(XmlDocument? styles) {
    if (styles == null) return const {};
    final custom = <int, String>{
      for (final f in styles.findAllElements('numFmt'))
        int.tryParse(f.getAttribute('numFmtId') ?? '') ?? -1:
            f.getAttribute('formatCode') ?? '',
    };
    bool isDate(int id) {
      if ((id >= 14 && id <= 22) || (id >= 45 && id <= 47)) return true;
      final code = custom[id];
      if (code == null) return false;
      // Drop quoted text and [colour]/[$-locale] parts before looking.
      final bare = code
          .replaceAll(RegExp(r'"[^"]*"'), '')
          .replaceAll(RegExp(r'\[[^\]]*\]'), '')
          .toLowerCase();
      return RegExp('[dy]').hasMatch(bare) ||
          (bare.contains('m') && bare.contains('h'));
    }

    final xfs = styles.findAllElements('cellXfs').firstOrNull;
    if (xfs == null) return const {};
    final dates = <int>{};
    var i = 0;
    for (final xf in xfs.findElements('xf')) {
      if (isDate(int.tryParse(xf.getAttribute('numFmtId') ?? '') ?? 0)) {
        dates.add(i);
      }
      i++;
    }
    return dates;
  }

  /// An Excel day serial as `yyyy-mm-dd`, with the time when it has one.
  static String date(num serial, [bool base1904 = false]) {
    final base = base1904 ? DateTime.utc(1904) : DateTime.utc(1899, 12, 30);
    final at = base.add(
      Duration(milliseconds: (serial * Duration.millisecondsPerDay).round()),
    );
    String two(int n) => n.toString().padLeft(2, '0');
    final day = '${at.year}-${two(at.month)}-${two(at.day)}';
    if (at.hour == 0 && at.minute == 0 && at.second == 0) return day;
    return '$day ${two(at.hour)}:${two(at.minute)}:${two(at.second)}';
  }

  /// 1500 → "1500", 1500.5 → "1500.5", without float noise (0.1+0.2).
  static String number(num n) {
    if (n == n.roundToDouble()) return n.toInt().toString();
    final fixed = n.toStringAsFixed(6);
    return fixed.replaceFirst(RegExp(r'0+$'), '');
  }
}

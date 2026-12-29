import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';

import 'hk_sheet.dart';
import 'xls_reader.dart';
import 'xlsx_reader.dart';
import 'package:archive/archive.dart';

/// A named table of text cells (first row = header).
typedef Sheet = ({String name, List<List<String>> rows});

/// Turns sheets into `.xlsx` / `.csv` bytes and back. Cells are text, as in
/// Hysab Kytab's own export, so amounts never pass through floating point.
abstract final class SpreadsheetCodec {
  static const String activitiesSheet = 'ACTIVITIES';

  /// An `.xlsx` with one worksheet per [sheets] entry, in order.
  static List<int> encodeXlsx(List<Sheet> sheets) {
    final book = Excel.createExcel();
    final placeholder = book.getDefaultSheet()!;
    for (final s in sheets) {
      final sheet = book[s.name];
      for (final row in s.rows) {
        sheet.appendRow([for (final c in row) TextCellValue(c)]);
      }
    }
    if (!sheets.any((s) => s.name == placeholder)) book.delete(placeholder);
    book.setDefaultSheet(sheets.first.name);
    return book.encode()!;
  }

  /// Every worksheet in an `.xlsx`, cells as trimmed text.
  static List<Sheet> decodeXlsx(List<int> bytes) {
    final book = Excel.decodeBytes(bytes);
    return [
      for (final name in book.tables.keys)
        (
          name: name,
          rows: [
            for (final row in book.tables[name]!.rows)
              [for (final cell in row) _text(cell?.value)],
          ],
        ),
    ];
  }

  /// Typed cells (a date or amount entered in a spreadsheet app) come out
  /// as [XlsxReader] writes them: `2024-12-20`, `2024-12-20 14:30:00`,
  /// `14:30`, `1500.5`. The package's ISO form (`…T00:00:00.000Z`) didn't
  /// read as a date.
  static String _text(CellValue? v) {
    String two(int n) => n.toString().padLeft(2, '0');
    return switch (v) {
      null => '',
      TextCellValue(:final value) => (value.text ?? '').trim(),
      DateCellValue(:final year, :final month, :final day) =>
        '$year-${two(month)}-${two(day)}',
      DateTimeCellValue(
        :final year,
        :final month,
        :final day,
        :final hour,
        :final minute,
        :final second,
      ) =>
        '$year-${two(month)}-${two(day)} '
            '${two(hour)}:${two(minute)}:${two(second)}',
      TimeCellValue(:final hour, :final minute) =>
        '${two(hour)}:${two(minute)}',
      DoubleCellValue(:final value) => XlsxReader.number(value),
      _ => v.toString().trim(),
    };
  }

  /// UTF-8 CSV with a byte-order mark so Excel shows Urdu correctly.
  static List<int> encodeCsv(List<List<String>> rows) =>
      utf8.encode(Csv(addBom: true).encode(rows));

  static List<List<String>> decodeCsv(List<int> bytes) {
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('﻿')) text = text.substring(1);
    return [
      for (final row in Csv().decode(text)) [for (final c in row) '$c'.trim()],
    ];
  }

  /// Every sheet in any supported file, detected from its bytes: legacy
  /// `.xls` (Hysab Kytab's own export), `.xlsx`, or CSV (one sheet named
  /// [activitiesSheet]). Throws [FormatException] when unreadable.
  static List<Sheet> decode(List<int> bytes) {
    if (looksLikeDatabase(bytes)) {
      throw const FormatException(databaseFile);
    }
    if (XlsReader.looksLikeXls(bytes)) return XlsReader.read(bytes);
    if (bytes.length > 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
      return _decodeZip(bytes);
    }
    final rows = decodeCsv(bytes);
    // Binary that isn't a spreadsheet decodes to junk "text"; a real CSV
    // never has NUL characters.
    if (rows.any((r) => r.any((c) => c.contains('\u0000')))) {
      throw const FormatException('Not a spreadsheet or CSV');
    }
    return [(name: activitiesSheet, rows: rows)];
  }

  /// An `.xlsx` (by the `excel` package, else [XlsxReader]), or a plain
  /// zip holding spreadsheets, such as an export sent by email (#198).
  /// Failure messages name only error types, never the file's contents:
  /// they go into import problem reports.
  static List<Sheet> _decodeZip(List<int> bytes) {
    Object first;
    try {
      return decodeXlsx(bytes);
    } catch (e) {
      first = e;
    }
    final Archive zip;
    try {
      zip = ZipDecoder().decodeBytes(bytes);
    } catch (e) {
      throw FormatException('zip: ${e.runtimeType}');
    }
    // Kharcha's own backup is a zip too: it belongs in Restore.
    if (zip.findFile('manifest.json') != null &&
        (zip.findFile('data.db') != null ||
            zip.findFile('payload.bin') != null)) {
      throw const FormatException(kharchaBackup);
    }
    if (zip.findFile('xl/workbook.xml') != null) {
      try {
        return XlsxReader.read(zip);
      } catch (e) {
        throw FormatException('xlsx: ${first.runtimeType}, ${e.runtimeType}');
      }
    }
    // Spreadsheets inside: Excel files first, then CSVs named after the
    // file ("activities.csv" → ACTIVITIES).
    final sheets = <Sheet>[];
    final files =
        zip.files.where((f) {
          final name = f.name.split('/').last;
          return f.isFile &&
              !f.name.startsWith('__MACOSX/') &&
              !name.startsWith('.') &&
              RegExp(r'\.(xlsx|xls|csv)$', caseSensitive: false).hasMatch(name);
        }).toList()..sort(
          (a, b) => (a.name.toLowerCase().endsWith('.csv') ? 1 : 0).compareTo(
            b.name.toLowerCase().endsWith('.csv') ? 1 : 0,
          ),
        );
    for (final f in files) {
      final content = f.content as List<int>;
      final name = f.name.split('/').last;
      try {
        if (name.toLowerCase().endsWith('.csv')) {
          sheets.add((
            name: name.substring(0, name.length - 4).toUpperCase(),
            rows: decodeCsv(content),
          ));
        } else if (XlsReader.looksLikeXls(content)) {
          sheets.addAll(XlsReader.read(content));
        } else {
          final inner = ZipDecoder().decodeBytes(content);
          sheets.addAll(_tryXlsx(content, inner));
        }
      } on FormatException catch (e) {
        if (e.message == XlsReader.encrypted) rethrow;
      } catch (_) {
        // One bad file among several: use the rest.
      }
    }
    if (sheets.isEmpty) throw const FormatException('zip: no spreadsheet');
    return sheets;
  }

  static List<Sheet> _tryXlsx(List<int> bytes, Archive zip) {
    try {
      return decodeXlsx(bytes);
    } catch (_) {
      return XlsxReader.read(zip);
    }
  }

  /// [FormatException.message] for a database file (an app's own backup,
  /// such as Hysab Kytab's .db), which can't be imported directly.
  static const databaseFile = 'database';

  /// [FormatException.message] for a `.kharcha` backup, which is restored,
  /// not imported.
  static const kharchaBackup = 'kharcha backup';

  /// SQLite files start with "SQLite format 3" and a NUL.
  static bool looksLikeDatabase(List<int> bytes) {
    const magic = 'SQLite format 3\u0000';
    if (bytes.length < magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[i] != magic.codeUnitAt(i)) return false;
    }
    return true;
  }

  /// The sheet called [name] (any case), or null.
  static Sheet? named(List<Sheet> sheets, String name) {
    for (final s in sheets) {
      if (s.name.toUpperCase() == name.toUpperCase()) return s;
    }
    return null;
  }

  /// The ACTIVITIES table; else the first sheet with Hysab Kytab's
  /// columns under another name (its account-data export keeps them on
  /// "transactions", after a summary); else the first sheet.
  static List<List<String>> activities(List<Sheet> sheets) =>
      (named(sheets, activitiesSheet) ??
              sheets
                  .where((s) => HkSheet.headerIndex(s.rows) >= 0)
                  .firstOrNull ??
              sheets.first)
          .rows;
}

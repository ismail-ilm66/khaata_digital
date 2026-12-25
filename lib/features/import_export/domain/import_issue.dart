import 'package:equatable/equatable.dart';

import '../data/hk_sheet.dart';

/// Why an import didn't fully work, sent to the team so files from other
/// apps can be supported (DECISIONS #189). Only the file's shape: never a
/// row, amount, name or note.
class ImportIssue extends Equatable {
  const ImportIssue({
    required this.problem,
    required this.step,
    this.reason = '',
    this.format = '',
    this.extension = '',
    this.sheets = const [],
    this.header = const [],
    this.headerRow = -1,
    this.rows = 0,
    this.records = 0,
    this.unreadable = 0,
    this.unpaired = 0,
  });

  /// unreadable, empty, failed or partial (some rows skipped).
  final String problem;

  /// read, map, backup or import.
  final String step;

  /// The rule broken, as ImportService.failureReason gives it.
  final String reason;

  /// hysabKytab, mapped, or empty when not recognised.
  final String format;

  /// xls, xlsx, csv…
  final String extension;
  final List<String> sheets;

  /// The column names (see [columns]) and the row they're on.
  final List<String> header;
  final int headerRow;

  /// Rows in the table, records read, rows skipped as unreadable, and
  /// transfers with no partner.
  final int rows;
  final int records;
  final int unreadable;
  final int unpaired;

  /// Words that name a column in Hysab Kytab, Kharcha or a bank export.
  static final _known = {
    for (final c in HkColumns.all) _norm(c),
    for (final c in const [
      'Type',
      'Voucher Desc',
      'Base Currency',
      'Fc Amount',
      'Fc Rate',
      'Event Id',
      'Event Name',
      'Date',
      'Amount',
      'Note',
      'Notes',
      'Category',
      'Account',
      'Debit',
      'Credit',
      'Details',
      'Narration',
      'Balance',
      'Title',
      'Memo',
      'Payee',
      'Remarks',
      'Particulars',
      'Withdrawal',
      'Deposit',
      'Reference',
      'Name',
    ])
      _norm(c),
  };

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

  /// The column names in the first rows of [rows]: the first row whose
  /// cells are mostly known column names (two at least), so a row of the
  /// user's data is never taken for it. Cells with a digit become "#", as no column name needs one.
  static (int, List<String>) columns(List<List<String>> rows) {
    for (var i = 0; i < rows.length && i < 10; i++) {
      final filled = rows[i].where((c) => c.trim().isNotEmpty).length;
      final known = rows[i].where((c) => _known.contains(_norm(c))).length;
      if (known >= 2 && known * 2 >= filled) {
        return (i, [for (final c in rows[i].take(30)) clean(c)]);
      }
    }
    return (-1, const []);
  }

  /// A short label (a column or sheet name) as it may be sent.
  /// A cell's shape without its contents (#198): digits become 9 and
  /// letters a, so "24-Dec-2024" reads "99-aaa-9999" and "Rs 1,500"
  /// "aa 9,999". Enough to see why a date or amount didn't read.
  static String mask(String s) {
    final t = s.trim();
    final shape = t
        .replaceAll(RegExp(r'\d'), '9')
        .replaceAll(RegExp(r'[^\s\d\p{P}\p{S}]', unicode: true), 'a');
    return shape.length <= 24 ? shape : shape.substring(0, 24);
  }

  static String clean(String s) {
    final t = s.trim();
    if (t.contains(RegExp(r'\d'))) return '#';
    return t.length <= 40 ? t : t.substring(0, 40);
  }

  ImportIssue copyWith({
    String? problem,
    String? step,
    String? reason,
    String? format,
    int? records,
    int? unreadable,
    int? unpaired,
  }) => ImportIssue(
    problem: problem ?? this.problem,
    step: step ?? this.step,
    reason: reason ?? this.reason,
    format: format ?? this.format,
    extension: extension,
    sheets: sheets,
    header: header,
    headerRow: headerRow,
    rows: rows,
    records: records ?? this.records,
    unreadable: unreadable ?? this.unreadable,
    unpaired: unpaired ?? this.unpaired,
  );

  @override
  List<Object?> get props => [
    problem,
    step,
    reason,
    format,
    extension,
    sheets,
    header,
    headerRow,
    rows,
    records,
    unreadable,
    unpaired,
  ];
}

/// Sends [ImportIssue]s. Never throws and never waits on the network.
abstract class ImportIssues {
  /// Sends the report; its id, so a file sent later can point to it.
  Future<String?> report(ImportIssue issue);
}

/// What became of a file the user chose to send (DECISIONS #200).
enum FileSendResult { sent, queued }

/// The file itself, sent only when the user agrees (DECISIONS #200), so
/// the team can see why it didn't import. Separate from [ImportIssues],
/// which never carry anything from the file.
abstract class ImportFiles {
  /// Larger files are refused here; email is the way for those.
  static const maxBytes = 4 * 1024 * 1024;

  /// Throws [ImportFileTooLarge] above [maxBytes].
  Future<FileSendResult> send({
    required String name,
    required List<int> bytes,
    String issueId = '',
    String format = '',
  });
}

class ImportFileTooLarge implements Exception {
  const ImportFileTooLarge();
}

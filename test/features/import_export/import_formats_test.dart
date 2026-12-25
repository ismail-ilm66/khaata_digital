import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/import_export/data/csv_mapper.dart';
import 'package:khaata_digital/features/import_export/data/import_service.dart';
import 'package:khaata_digital/features/import_export/data/spreadsheet_codec.dart';
import 'package:khaata_digital/features/import_export/data/xlsx_reader.dart';
import 'package:khaata_digital/features/import_export/domain/import_issue.dart';
import 'package:khaata_digital/features/import_export/domain/import_plan.dart';

/// Files the Hysab Kytab team sends by email failed to import (import
/// problem reports, DECISIONS #198).
Archive _zip(Map<String, String> files) {
  final a = Archive();
  for (final MapEntry(key: name, value: text) in files.entries) {
    final bytes = utf8.encode(text);
    a.addFile(ArchiveFile(name, bytes.length, bytes));
  }
  return a;
}

List<int> _bytes(Archive a) => ZipEncoder().encode(a)!;

/// A workbook as other tools write it: shared and inline strings, a date
/// style (built in and custom), a time, a decimal, a gap between cells.
Archive _workbook({bool styles = true}) => _zip({
  '[Content_Types].xml':
      '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"/>',
  'xl/workbook.xml':
      '<?xml version="1.0"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="ACTIVITIES" sheetId="1" r:id="rId1"/></sheets></workbook>',
  'xl/_rels/workbook.xml.rels':
      '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="worksheet" Target="worksheets/sheet1.xml"/></Relationships>',
  'xl/sharedStrings.xml':
      '<?xml version="1.0"?><sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><si><t>Date</t></si><si><t>Amount</t></si><si><r><t>Chai </t></r><r><t>والا</t></r></si></sst>',
  if (styles)
    'xl/styles.xml':
        '<?xml version="1.0"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><numFmts><numFmt numFmtId="164" formatCode="dd\\-mmm\\-yy;@"/></numFmts><cellXfs><xf numFmtId="0"/><xf numFmtId="14"/><xf numFmtId="164"/><xf numFmtId="4"/></cellXfs></styleSheet>',
  'xl/worksheets/sheet1.xml':
      '<?xml version="1.0"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>'
      '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c><c r="D1" t="inlineStr"><is><t>Note</t></is></c></row>'
      '<row r="2"><c r="A2" s="1"><v>45646</v></c><c r="B2" s="3"><v>1500.5</v></c><c r="D2" t="s"><v>2</v></c></row>'
      '<row r="4"><c r="A4" s="2"><v>45646.6041666667</v></c><c r="B4"><v>0.30000000000000004</v></c></row>'
      '</sheetData></worksheet>',
});

void main() {
  test('the plain reader gets values, dates and Urdu from any .xlsx', () {
    final sheet = XlsxReader.read(_workbook()).single;
    expect(sheet.name, 'ACTIVITIES');
    expect(sheet.rows, [
      ['Date', 'Amount', '', 'Note'],
      ['2024-12-20', '1500.5', '', 'Chai والا'],
      const <String>[],
      ['2024-12-20 14:30:00', '0.3'],
    ]);
  });

  test('without styles, numbers stay numbers', () {
    final rows = XlsxReader.read(_workbook(styles: false)).single.rows;
    expect(rows[1].first, '45646');
  });

  test('decode reads such a file, whichever reader manages it', () {
    final rows = SpreadsheetCodec.activities(
      SpreadsheetCodec.decode(_bytes(_workbook())),
    );
    expect(rows.first, ['Date', 'Amount', '', 'Note']);
    expect(rows[1][3], 'Chai والا');
  });

  test('a zip with a Hysab Kytab CSV inside imports it', () {
    const csv =
        'Voucher Type,Voucher Date,Voucher Amount,Description,Category Name,Account Name\n'
        'Expense,20/12/2024,500,Lunch,Food,Cash\n';
    final zip = _bytes(
      _zip({
        '__MACOSX/._activities.csv': 'junk',
        'export/notes.txt': 'hello',
        'export/activities.csv': csv,
      }),
    );
    final sheets = SpreadsheetCodec.decode(zip);
    expect(sheets.single.name, 'ACTIVITIES');
    expect(
      ImportService.isHysabKytab(SpreadsheetCodec.activities(sheets)),
      isTrue,
    );
  });

  test('a zip with nothing to import says so, naming no contents', () {
    final zip = _bytes(_zip({'photo.txt': 'secret words'}));
    expect(
      () => SpreadsheetCodec.decode(zip),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          'zip: no spreadsheet',
        ),
      ),
    );
  });

  group('the column-matching import reads more', () {
    DateTime? d(String s, [DateOrder o = DateOrder.dmy]) =>
        CsvMapper.parseDate(s, o);

    test('month names and AM/PM', () {
      expect(d('24-Dec-2024'), DateTime(2024, 12, 24, 12));
      expect(d('24 December 2024'), DateTime(2024, 12, 24, 12));
      expect(d('24/Dec/24'), DateTime(2024, 12, 24, 12));
      expect(d('Dec 24, 2024'), DateTime(2024, 12, 24, 12));
      expect(d('Sept 3rd 2024 2:30 PM'), DateTime(2024, 9, 3, 14, 30));
      expect(d('24-Dec-2024 12:05 am'), DateTime(2024, 12, 24, 0, 5));
      expect(d('31-Feb-2024'), isNull);
      expect(d('24-Foo-2024'), isNull);
      // The old forms still read.
      expect(d('25/08/2025 14:30'), DateTime(2025, 8, 25, 14, 30));
      expect(d('2025-08-25'), DateTime(2025, 8, 25, 12));
      expect(d('08-25-2025', DateOrder.mdy), DateTime(2025, 8, 25, 12));
    });

    test('amounts with currency, brackets and a trailing minus', () {
      expect(CsvMapper.cleanAmount('Rs. 1,500'), '1500');
      expect(CsvMapper.cleanAmount('PKR 1,500.50'), '1500.50');
      expect(CsvMapper.cleanAmount('₨1,500'), '1500');
      expect(CsvMapper.cleanAmount('(1,500)'), '-1500');
      expect(CsvMapper.cleanAmount('1,500-'), '-1500');
      expect(CsvMapper.cleanAmount('-250'), '-250');
      expect(CsvMapper.cleanAmount('+250'), '250');
      expect(CsvMapper.cleanAmount('Rs.'), '');
    });
  });

  test('reports show a cell\'s shape, never its contents', () {
    expect(ImportIssue.mask('24-Dec-2024'), '99-aaa-9999');
    expect(ImportIssue.mask('Rs 1,500'), 'aa 9,999');
    expect(ImportIssue.mask('چائے'), 'aaaa');
  });
}

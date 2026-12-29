import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/import_export/data/hk_sheet.dart';
import 'package:khaata_digital/features/import_export/data/spreadsheet_codec.dart';
import 'package:khaata_digital/features/import_export/domain/exchange_record.dart';

/// A Kharcha or Hysab Kytab .xlsx with rows typed in a spreadsheet app
/// (import report of 29 Dec): the app stores what's typed as date, time and
/// number cells rather than text, and every such row must still read.
/// Made-up rows.
void main() {
  List<int> book(List<List<CellValue>> rows) {
    final excel = Excel.createExcel();
    final sheet = excel[SpreadsheetCodec.activitiesSheet];
    for (final r in rows) {
      sheet.appendRow(r);
    }
    excel.delete(excel.getDefaultSheet()!);
    return excel.encode()!;
  }

  TextCellValue t(String s) => TextCellValue(s);

  test('date, date-time, time and number cells read like text', () {
    final bytes = book([
      [
        t(HkColumns.type),
        t(HkColumns.date),
        t(HkColumns.amount),
        t(HkColumns.category),
        t(HkColumns.account),
        t(HkColumns.time),
      ],
      [t('Expense'), t('03/12/2026'), t('-100'), t('Food'), t('Cash'), t('')],
      [
        t('Expense'),
        const DateCellValue(year: 2026, month: 12, day: 5),
        const IntCellValue(-250),
        t('Fuel'),
        t('Cash'),
        const TimeCellValue(hour: 18, minute: 40),
      ],
      [
        t('Income'),
        const DateTimeCellValue(
          year: 2026,
          month: 12,
          day: 7,
          hour: 9,
          minute: 15,
        ),
        const DoubleCellValue(1500.5),
        t('Salary'),
        t('Bank'),
        t(''),
      ],
    ]);
    final rows = SpreadsheetCodec.activities(SpreadsheetCodec.decode(bytes));
    final r = HkSheet.read(rows);

    expect(
      r.warnings.where((w) => w.kind == ExchangeWarningKind.unreadableRow),
      isEmpty,
    );
    expect(r.records, hasLength(3));
    expect(r.records[1].at, DateTime(2026, 12, 5, 18, 40));
    expect(r.records[1].amount.minor, 25000);
    expect(r.records[2].at, DateTime(2026, 12, 7, 9, 15));
    expect(r.records[2].amount.minor, 150050);
  });
}

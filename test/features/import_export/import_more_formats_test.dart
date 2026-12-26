import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/features/import_export/data/csv_mapper.dart';
import 'package:khaata_digital/features/import_export/data/hk_sheet.dart';
import 'package:khaata_digital/features/import_export/data/import_service.dart';
import 'package:khaata_digital/features/import_export/data/spreadsheet_codec.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

/// Import problem reports of 26 Dec (DECISIONS #205). Made-up rows.
void main() {
  test('Hysab Kytab\'s account-data export: the transactions sheet', () {
    List<String> tx(
      String type,
      String category,
      String account,
      String amount,
      String date, [
      String note = '',
    ]) => ['1', type, category, account, amount, date, '', '', '', note, 'PKR'];
    final sheets = <Sheet>[
      (
        name: 'summary',
        rows: [
          ['consumer_id', '1'],
          ['exported_on', '2026-12-24 02:25:24'],
        ],
      ),
      (
        name: 'accounts',
        rows: [
          ['account_title', 'bank', 'current_balance'],
        ],
      ),
      (
        name: 'transactions',
        rows: [
          [
            'consumer_id', 'vch_type', 'category_name', 'account_name', //
            'vch_amount', 'vch_date', 'vch_year', 'vch_month', 'vch_day',
            'vch_desc', 'vch_currency',
          ],
          tx('Expense', 'Food', 'Cash', '-1500', '24/12/2026', 'Lunch'),
          tx('Income', 'Salary', 'Bank', '90000', '01/12/2026'),
          tx('Transfer', '', 'Bank', '-5000', '02/12/2026'),
          tx('Transfer', '', 'Cash', '5000', '02/12/2026'),
        ],
      ),
    ];
    final rows = SpreadsheetCodec.activities(sheets);
    expect(ImportService.isHysabKytab(rows), isTrue);

    final r = HkSheet.read(rows);
    expect(r.warnings, isEmpty);
    expect(r.records.map((e) => e.type), [
      TransactionType.expense,
      TransactionType.income,
      TransactionType.transfer,
    ]);
    expect(r.records.first.note, 'Lunch');
    expect(r.records.first.at, DateTime(2026, 12, 24, 12));
    expect(r.records.last.account, 'Bank');
    expect(r.records.last.toAccount, 'Cash');
  });

  test('a transfer pairs anywhere on its day, not just the next row', () {
    final rows = [
      [HkColumns.type, HkColumns.date, HkColumns.amount, HkColumns.account],
      ['Transfer', '02/12/2026', '-5000', 'Bank'],
      ['Expense', '03/12/2026', '-100', 'Cash'],
      ['Expense', '01/12/2026', '-200', 'Cash'],
      ['Transfer', '02/12/2026', '5000', 'Cash'],
    ];
    final r = HkSheet.read(rows);
    expect(r.warnings, isEmpty);
    final transfer = r.records.singleWhere(
      (e) => e.type == TransactionType.transfer,
    );
    expect((transfer.account, transfer.toAccount), ('Bank', 'Cash'));
  });

  test('Money Manager: Income/Expense says the type of positive amounts', () {
    final header = [
      'Date', 'Account', 'Category', 'Subcategory', 'Note', 'PKR', //
      'Income/Expense', 'Description', 'Amount', 'Currency', 'Account',
    ];
    final m = CsvMapper.guess(header)!;
    expect(m.type, 6);
    expect(m.amount, 8);
    List<String> row(String type, String amount) => [
      '2026-12-01T10:00:00.000Z', 'Cash', 'Food', '', '', amount, type, //
      '', amount, 'PKR', amount,
    ];
    final r = CsvMapper.read(
      [
        header,
        row('Exp.', '1500'),
        row('Expense', '200'),
        row('Income', '90000'),
        row('Transfer-Out', '5000'),
        row('Transfer-In', '5000'),
      ],
      m,
      currency: Currency.pkr,
    );
    expect(r.records.map((e) => e.type), [
      TransactionType.expense,
      TransactionType.expense,
      TransactionType.income,
      TransactionType.expense,
      TransactionType.income,
    ]);
  });
}

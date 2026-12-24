import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/import_export/data/hk_sheet.dart';
import 'package:khaata_digital/features/import_export/data/import_service.dart';
import 'package:khaata_digital/features/import_export/data/spreadsheet_codec.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

/// A newer Hysab Kytab export (user email, Dec 2026; DECISIONS #189): a
/// title row above the header, "Voucher Desc", dates with a time, and the
/// CATEGORIES table stacked under the activities. Made-up rows.
void main() {
  const header = [
    'Voucher Amount',
    'Voucher Desc',
    'Voucher Date',
    'Voucher Type',
    'Category Name',
    'Account Name',
    'Place',
    'Fc Amount',
    'Fc Rate',
    'Event Id',
    'Base Currency',
    'Event Name',
  ];
  List<String> row(
    String amount,
    String note,
    String at,
    String type,
    String category,
    String account,
  ) => [amount, note, at, type, category, account, '', '0', '', '0', 'PKR', ''];

  final rows = [
    ['ACTIVITIES'],
    header,
    row(
      '-2165',
      'Mart 26 Nov',
      '2024-12-20 02:01:24',
      'Expense',
      'Grocery',
      'Alfalah Credit Card',
    ),
    row(
      '-1000',
      'Fatima',
      '2024-12-20 12:30:43',
      'Expense',
      'Rent Paid',
      'Cash',
    ),
    row(
      '-500',
      'Cash for Jazz Cash',
      '2024-12-20 14:15:11',
      'Transfer',
      '',
      'Cash',
    ),
    row(
      '500',
      'Cash for Jazz Cash',
      '2024-12-20 14:15:11',
      'Transfer',
      '',
      'Jazz Cash',
    ),
    row('50000', 'December', '2024-12-21 09:00:00', 'Income', 'Salary', 'HBL'),
    <String>[],
    ['CATEGORIES'],
    ['Title', 'Type', '', 'Balance'],
    ['Salary', 'Income', '', '907355'],
  ];

  test('is recognised under its title row', () {
    expect(HkSheet.headerIndex(rows), 1);
    expect(ImportService.isHysabKytab(rows), isTrue);
  });

  test('reads every activity, with its time, and stops at CATEGORIES', () {
    final result = HkSheet.read(rows);
    expect(result.warnings, isEmpty);
    final r = result.records;
    expect(r.map((x) => x.type), [
      TransactionType.expense,
      TransactionType.expense,
      TransactionType.transfer,
      TransactionType.income,
    ]);
    expect(r.first.amount, Money.major(2165, Currency.pkr));
    expect(r.first.note, 'Mart 26 Nov');
    expect(r.first.category, 'Grocery');
    expect(r.first.account, 'Alfalah Credit Card');
    expect(r.first.at, DateTime(2024, 12, 20, 2, 1));
    expect(r[2].account, 'Cash');
    expect(r[2].toAccount, 'Jazz Cash');
    expect(r.last.at, DateTime(2024, 12, 21, 9));
  });

  test('the same file as CSV', () {
    final csv = rows.map((r) => r.join(',')).join('\r\n');
    final sheets = SpreadsheetCodec.decode(utf8.encode(csv));
    final table = SpreadsheetCodec.activities(sheets);
    expect(ImportService.isHysabKytab(table), isTrue);
    expect(HkSheet.read(table).records, hasLength(4));
  });
}

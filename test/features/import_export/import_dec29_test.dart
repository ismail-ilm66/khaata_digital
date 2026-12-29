import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/import_export/data/hk_sheet.dart';

/// Import problem reports of 29 Dec (DECISIONS #223). Made-up rows.
void main() {
  const header = [
    'consumer_id', 'vch_type', 'category_name', 'account_name', //
    'vch_amount', 'vch_date', 'vch_year', 'vch_month', 'vch_day',
    'vch_desc', 'vch_currency',
  ];
  List<String> tx(String type, String amount, String date, [String ymd = '']) {
    final p = ymd.split('-');
    return [
      '1', type, 'Food', 'Cash', amount, date, //
      if (p.length == 3) ...p else ...['', '', ''],
      '', 'PKR',
    ];
  }

  test('account-data export: "12 Dec 2024" dates, and the day columns '
      'when the date cell is something else', () {
    final r = HkSheet.read([
      header,
      tx('Expense', '-500', '12 Dec 2024'),
      tx('Expense', '-600', '3-Sept-2024'),
      tx('Income', '900', '1 January 2025 09:30'),
      tx('Expense', '-700', '45632.5', '2024-11-30'),
      tx('Expense', '-800', '24/12/2026'),
    ]);
    expect(r.warnings, isEmpty);
    expect(r.records.map((e) => e.at), [
      DateTime(2024, 12, 12, 12),
      DateTime(2024, 9, 3, 12),
      DateTime(2025, 1, 1, 9, 30),
      DateTime(2024, 11, 30, 12),
      DateTime(2026, 12, 24, 12),
    ]);
  });

  test('impossible dates still don\'t read', () {
    final r = HkSheet.read([
      header,
      tx('Expense', '-500', '31 Feb 2024'),
      tx('Expense', '-500', '12 Foo 2024'),
      tx('Expense', '-500', 'soon', '2024-13-01'),
    ]);
    expect(r.records, isEmpty);
    expect(r.warnings, hasLength(3));
  });

  test('why transfer halves found no partner, counted', () {
    final rows = [
      [HkColumns.type, HkColumns.date, HkColumns.amount, HkColumns.account],
      ['Transfer', '01/12/2026', '-100', 'Bank'], // alone that day
      ['Transfer', '02/12/2026', '5000', 'Bank'], // twin: both money in
      ['Transfer', '02/12/2026', '5000', 'Cash'],
      ['Transfer', '03/12/2026', '-1000', 'Bank'], // sizes differ (a fee)
      ['Transfer', '03/12/2026', '990', 'Cash'],
      ['Transfer', '04/12/2026', '-300', 'Bank'], // paired…
      ['Transfer', '04/12/2026', '300', 'Cash'],
      ['Transfer', '04/12/2026', '300', 'Wallet'], // …so this one's left
    ];
    final r = HkSheet.read(rows);
    final lines = [for (final w in r.warnings) w.row];
    expect(lines, [2, 3, 4, 5, 6, 9]);
    expect(HkSheet.unpairedReasons(rows, lines), (
      alone: 1,
      twin: 2,
      size: 2,
      taken: 1,
    ));
  });
}

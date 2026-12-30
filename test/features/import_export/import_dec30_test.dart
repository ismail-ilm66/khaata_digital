import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/import_export/data/hk_sheet.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

/// Import problem reports of 30 Dec (DECISIONS #227): Hysab Kytab's older
/// export (an "Event" column, the ACTIVITIES sheet alone) writes a
/// transfer as one row. Made-up rows.
void main() {
  const header = [
    'Voucher Type', 'Voucher Date', 'Voucher Amount', 'Description', //
    'Category Name', 'Account Name', 'Tags', 'Event',
  ];
  List<String> row(
    String type,
    String amount,
    String account, {
    String category = '',
    String note = '',
    String date = '01/12/2026',
  }) => [type, date, amount, note, category, account, '', ''];

  test('a one-row transfer naming the other account becomes a transfer; '
      'the sign says which way', () {
    final r = HkSheet.read([
      header,
      row('Expense', '-200', 'Cash', category: 'Food'),
      row('Expense', '-50', 'JazzCash', category: 'Mobile'),
      // Out of Bank into Cash, named as the category.
      row('Transfer', '-5000', 'Bank', category: 'Cash'),
      // Into Bank from JazzCash, named as the whole description.
      row('Transfer', '2000', 'Bank', note: 'jazzcash', date: '02/12/2026'),
      // Names no account: a balance change on Bank, as before.
      row('Transfer', '-300', 'Bank', category: 'Transfer', date: '03/12/2026'),
    ]);
    final transfers = [
      for (final e in r.records)
        if (e.type == TransactionType.transfer) e,
    ];
    expect(
      [for (final t in transfers) (t.account, t.toAccount, t.amount.minor)],
      [('Bank', 'Cash', 500000), ('JazzCash', 'Bank', 200000)],
    );
    expect(transfers.every((t) => t.category == null), isTrue);
    expect(r.warnings.single.row, 6);
    expect(r.records.last.type, TransactionType.adjustment);
  });

  test('two halves still pair, even when each names the other', () {
    final r = HkSheet.read([
      header,
      row('Transfer', '1000', 'Cash', category: 'Bank'),
      row('Transfer', '-1000', 'Bank', category: 'Cash'),
    ]);
    expect(r.warnings, isEmpty);
    final t = r.records.single;
    expect(
      (t.type, t.account, t.toAccount),
      (TransactionType.transfer, 'Bank', 'Cash'),
    );
  });

  test('what unpaired rows carry, counted for the report', () {
    final rows = [
      header,
      row('Expense', '-200', 'Cash', category: 'Food'),
      row('Transfer', '-100', 'Bank', category: 'Transfer'),
      row('Transfer', '-200', 'Bank', note: 'to my wife'),
      row('Transfer', '-300', 'Bank', category: 'No Category'),
    ];
    final r = HkSheet.read(rows);
    final lines = [for (final w in r.warnings) w.row];
    expect(lines, [3, 4, 5]);
    expect(HkSheet.unpairedCells(rows, lines), (
      category: 1,
      description: 1,
      named: 0,
    ));
  });
}

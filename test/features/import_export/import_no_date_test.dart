import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/features/import_export/data/csv_mapper.dart';
import 'package:khaata_digital/features/import_export/data/firestore_import_issues.dart';
import 'package:khaata_digital/features/import_export/data/hk_sheet.dart';
import 'package:khaata_digital/features/import_export/data/import_service.dart';
import 'package:khaata_digital/features/import_export/domain/exchange_record.dart';
import 'package:khaata_digital/features/import_export/domain/import_issue.dart';
import 'package:khaata_digital/features/import_export/domain/import_plan.dart';
import 'package:khaata_digital/features/import_export/presentation/import_bloc.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

/// Import problem reports of 27–28 Dec (DECISIONS #209). Made-up rows.
void main() {
  const header = [
    HkColumns.type,
    HkColumns.date,
    HkColumns.amount,
    HkColumns.category,
    HkColumns.account,
    HkColumns.tags,
  ];

  group('Hysab Kytab rows exported without a date', () {
    test('are kept on the day of the row above, tagged', () {
      final r = HkSheet.read([
        header,
        ['Expense', '', '-50', 'Food', 'Cash', ''], // top: the day below
        ['Expense', '03/12/2026', '-100', 'Food', 'Cash', ''],
        ['Expense', '', '-200', 'Fuel', 'Cash', 'Car'],
        ['Income', '', '900', 'Salary', 'Bank', ''],
        ['Expense', '09/12/2026', '-300', 'Food', 'Cash', ''],
      ], noDateTag: 'Date missing');
      expect(r.records, hasLength(5));
      expect(r.records.map((e) => e.at.day), [3, 3, 3, 3, 9]);
      expect(r.records[0].tags, ['Date missing']);
      expect(r.records[1].tags, isEmpty);
      expect(r.records[2].tags, ['Car', 'Date missing']);
      expect(r.warnings.map((w) => (w.row, w.kind, w.detail)), [
        (2, ExchangeWarningKind.noDate, 'Date missing'),
        (4, ExchangeWarningKind.noDate, 'Date missing'),
        (5, ExchangeWarningKind.noDate, 'Date missing'),
      ]);
    });

    test('a transfer\'s halves pair even when given different days', () {
      final r = HkSheet.read([
        header,
        ['Expense', '03/12/2026', '-100', 'Food', 'Cash', ''],
        ['Transfer', '', '-5000', '', 'Bank', ''],
        ['Expense', '07/12/2026', '-100', 'Food', 'Cash', ''],
        ['Transfer', '', '5000', '', 'Wallet', ''],
      ]);
      expect(
        r.warnings.where((w) => w.kind != ExchangeWarningKind.noDate),
        isEmpty,
      );
      final t = r.records.singleWhere(
        (e) => e.type == TransactionType.transfer,
      );
      expect((t.account, t.toAccount, t.at.day), ('Bank', 'Wallet', 3));
    });

    test('with no dated row at all, nothing is guessed', () {
      final r = HkSheet.read([
        header,
        ['Expense', '', '-50', 'Food', 'Cash', ''],
      ]);
      expect(r.records, isEmpty);
      expect(r.warnings.single.kind, ExchangeWarningKind.unreadableRow);
    });

    test('the team hears how many, as kept rows, not unreadable', () async {
      await setUpTestApp();
      final bloc = getIt<ImportBloc>();
      final settled = bloc.stream.firstWhere(
        (s) => s.step != ImportStep.reading,
      );
      bloc.add(
        ImportFileChosen((
          name: 'HK.csv',
          bytes:
              '${HkColumns.type},${HkColumns.date},${HkColumns.amount},'
                      '${HkColumns.account}\n'
                      'Expense,03/12/2026,-100,Cash\n'
                      'Expense,,-200,Cash\n'
                  .codeUnits,
        )),
      );
      await settled;
      await Future<void>.delayed(Duration.zero);
      await bloc.close();
      final issue =
          (getIt<ImportIssues>() as RecordingImportIssues).sent.single;
      expect(issue.problem, 'partial');
      expect(issue.reason, 'no date 1');
      expect((issue.records, issue.unreadable), (2, 0));
    });
  });

  test(
    'two "people" moving money between them: the busier is an account',
    () async {
      final db = testDb();
      addTearDown(db.close);
      List<String> t(String date, String amount, String account) => [
        'Transfer',
        date,
        amount,
        '',
        account,
        '',
      ];
      final rows = [
        header,
        // Gold and Locker are only ever in transfers, and look like
        // nobody's account; Bilal is a person.
        t('01/12/2026', '-1000', 'Bank'), t('01/12/2026', '1000', 'Locker'),
        t('02/12/2026', '-2000', 'Bank'), t('02/12/2026', '2000', 'Locker'),
        t('03/12/2026', '-500', 'Locker'), t('03/12/2026', '500', 'Gold'),
        t('04/12/2026', '-300', 'Bank'), t('04/12/2026', '300', 'Bilal'),
        ['Expense', '05/12/2026', '-10', 'Food', 'Bank', ''],
      ];
      final importer = ImportService(db);
      final d = await importer.draftFile([
        (name: 'ACTIVITIES', rows: rows),
      ], currency: Currency.pkr);
      final role = {for (final n in d.names) n.name: n.role};
      expect(role['Locker'], ImportRole.account);
      expect(role['Gold'], ImportRole.person);
      expect(role['Bilal'], ImportRole.person);
      final report = await importer.run(d);
      expect(report.skipped, isEmpty);
    },
  );

  group('a mapped file says what is wrong with a row', () {
    const m = CsvMapping(date: 0, amount: 1, account: 2);
    ExchangeResult read(List<List<String>> rows) => CsvMapper.read(
      [
        ['Date', 'Amount', 'Account'],
        ...rows,
      ],
      m,
      currency: Currency.pkr,
    );

    test('an amount of 0 is skipped as that, not as unreadable', () {
      final r = read([
        ['2026-12-01 10:00:00', '0.0', 'Cash'],
        ['2026-12-01 11:00:00', '250', 'Cash'],
      ]);
      expect(r.records, hasLength(1));
      expect(r.warnings.single.kind, ExchangeWarningKind.zeroAmount);
    });

    test('no account name keeps the row in No Account', () {
      final r = read([
        ['2026-12-01 10:00:00', '-250', ''],
      ]);
      expect(r.records.single.account, HkColumns.noAccount);
      expect(r.warnings.single.kind, ExchangeWarningKind.noAccount);
    });
  });
}

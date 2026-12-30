import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/features/import_export/data/firestore_import_files.dart';
import 'package:khaata_digital/features/import_export/data/firestore_import_issues.dart';
import 'package:khaata_digital/features/import_export/domain/import_issue.dart';
import 'package:khaata_digital/features/import_export/presentation/import_bloc.dart';

import '../../helpers/test_app.dart';

/// A file that doesn't fully import tells the team why, with its shape and
/// never its rows (DECISIONS #189).
void main() {
  setUp(setUpTestApp);

  Future<List<ImportIssue>> choose(String name, String text) async {
    final bloc = getIt<ImportBloc>();
    final settled = bloc.stream.firstWhere((s) => s.step != ImportStep.reading);
    bloc.add(ImportFileChosen((name: name, bytes: text.codeUnits)));
    await settled;
    await Future<void>.delayed(Duration.zero);
    await bloc.close();
    return (getIt<ImportIssues>() as RecordingImportIssues).sent;
  }

  test('column names are sent only from a real header row', () {
    final (row, names) = ImportIssue.columns([
      ['20/12/2024', 'Mart', '-2165', 'Ali Khan'],
      ['Voucher Amount', 'Voucher Desc', 'Account 2', 'Voucher Date', 'Gst'],
    ]);
    expect(row, 1);
    expect(names, [
      'Voucher Amount',
      'Voucher Desc',
      '#',
      'Voucher Date',
      'Gst',
    ]);
    // Mostly the user's own words: not a header, nothing sent.
    expect(
      ImportIssue.columns([
        ['Amount', 'Date', 'Ali Khan', 'Mart', 'Cash'],
      ]).$1,
      -1,
    );
  });

  test('a Hysab Kytab file with unreadable rows: its shape, no rows', () async {
    final sent = await choose(
      'HK export 2024.csv',
      'ACTIVITIES\n'
          'Voucher Amount,Voucher Desc,Voucher Date,Voucher Type,Account Name\n'
          '-2165,Mart,2024-12-20 02:01:24,Expense,Cash\n'
          '-900,Ali Khan,next tuesday,Expense,Cash\n',
    );
    final issue = sent.single;
    expect(issue.problem, 'partial');
    expect(issue.step, 'read');
    expect(issue.format, 'hysabKytab');
    expect(issue.extension, 'csv');
    expect(issue.headerRow, 1);
    expect(issue.header, contains('Voucher Desc'));
    expect((issue.rows, issue.records, issue.unreadable), (4, 1, 1));
    // How the row that didn't read looks, masked (#217).
    expect(issue.reason, 'date "aaaa aaaaaaa" amount "-999" type "Expense"');
    final everything = '${issue.props}';
    for (final private in ['Mart', 'Ali Khan', '2165', 'tuesday', '2024']) {
      expect(everything, isNot(contains(private)));
    }
  });

  test(
    'unpaired transfers: why, counted, with one masked example (#223)',
    () async {
      final sent = await choose(
        'HK.csv',
        'Voucher Type,Voucher Date,Voucher Amount,Account Name\n'
            'Transfer,02/12/2026,5000,Meezan\n'
            'Transfer,02/12/2026,5000,Cash\n'
            'Transfer,05/12/2026,-250,Cash\n'
            'Expense,05/12/2026,-90,Cash\n',
      );
      final issue = sent.single;
      expect(issue.problem, 'partial');
      expect(issue.unpaired, 3);
      expect(
        issue.reason,
        'unpaired alone 1 twin 2 size 0 taken 0 cat 0 desc 0 named 0, '
        'e.g. date "99/99/9999" amount "9999"',
      );
      expect('${issue.props}', isNot(contains('Meezan')));
    },
  );

  test('a file that cannot be read at all', () async {
    final sent = await choose('photo.xlsx', 'PK\x03\x04 not really a zip');
    expect(sent.single.problem, 'unreadable');
    expect(sent.single.extension, 'xlsx');
  });

  test('a clean import sends nothing', () async {
    final sent = await choose(
      'export.csv',
      'Voucher Amount,Voucher Date,Voucher Type,Account Name\n'
          '-100,20/12/2024,Expense,Cash\n',
    );
    expect(sent, isEmpty);
  });

  group('sending the file itself, only when the user agrees (#200)', () {
    Future<ImportBloc> failed(List<int> bytes) async {
      final bloc = getIt<ImportBloc>();
      final offered = bloc.stream.firstWhere((s) => s.send == FileSend.offer);
      bloc.add(ImportFileChosen((name: 'HK team.xlsx', bytes: bytes)));
      await offered;
      return bloc;
    }

    RecordingImportFiles files() =>
        getIt<ImportFiles>() as RecordingImportFiles;

    test(
      'offered after a reported problem; nothing sent until asked',
      () async {
        final bloc = await failed('PK\x03\x04 not really a zip'.codeUnits);
        expect(files().sent, isEmpty);
        final done = bloc.stream.firstWhere((s) => s.send == FileSend.sent);
        bloc.add(const ImportFileSent());
        await done;
        final f = files().sent.single;
        expect(f.name, 'HK team.xlsx');
        expect(f.bytes, 'PK\x03\x04 not really a zip'.codeUnits);
        expect(f.issueId, 'issue1', reason: 'points to its import report');
        // Sent once: a second tap does nothing.
        bloc.add(const ImportFileSent());
        await Future<void>.delayed(Duration.zero);
        expect(files().sent, hasLength(1));
        await bloc.close();
      },
    );

    test('a file over 4 MB is refused with a message', () async {
      final bloc = await failed(List.filled(ImportFiles.maxBytes + 1, 7));
      final done = bloc.stream.firstWhere((s) => s.send == FileSend.tooLarge);
      bloc.add(const ImportFileSent());
      await done;
      expect(files().sent, isEmpty);
      await bloc.close();
    });

    test('not offered after a clean import', () async {
      final bloc = getIt<ImportBloc>();
      final settled = bloc.stream.firstWhere(
        (s) => s.step != ImportStep.reading,
      );
      bloc.add(
        ImportFileChosen((
          name: 'export.csv',
          bytes:
              'Voucher Amount,Voucher Date,Voucher Type,Account Name\n'
                      '-100,20/12/2024,Expense,Cash\n'
                  .codeUnits,
        )),
      );
      await settled;
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.send, FileSend.none);
      await bloc.close();
    });
  });
}

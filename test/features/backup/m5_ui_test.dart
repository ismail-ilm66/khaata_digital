import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/files/file_gateway.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/backup/data/backup_archive.dart';
import 'package:khaata_digital/features/backup/data/backup_service.dart';
import 'package:khaata_digital/features/backup/presentation/backup_screen.dart';
import 'package:khaata_digital/features/import_export/data/firestore_import_files.dart';
import 'package:khaata_digital/features/import_export/data/firestore_import_issues.dart';
import 'package:khaata_digital/features/import_export/domain/import_issue.dart';
import 'package:khaata_digital/features/import_export/presentation/import_screen.dart';

import '../../helpers/fake_files.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/test_receipts.dart';
import '../../helpers/ui.dart';

void main() {
  late AppDatabase db;
  late FakeFileGateway files;

  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() async {
    db = await setUpTestApp();
    files = getIt<FileGateway>() as FakeFileGateway;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  Future<void> openMore(WidgetTester t, String tile) async {
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text('More'),
      ),
    );
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(Key(tile)));
  }

  Future<String> cashId() async =>
      (await db.accountsDao.balances()).single.account.id;

  testWidgets('More shows backup age; Home never asks (#149)', (t) async {
    await t.runAsync(() async => TestLedger(db).expense(await cashId(), 5000));
    await start(t);
    expect(find.byKey(const Key('backupNudge')), findsNothing);

    await openMore(t, 'backupTile');
    expect(find.byType(BackupScreen), findsOneWidget);
    expect(find.text('No backup yet'), findsOneWidget);

    await t.tap(find.byKey(const Key('backupToFile')));
    await waitFor(t, find.text('Backup saved'));
    expect(files.saved.single.name, endsWith('.kharcha'));
    expect(find.text('Last backup'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    await waitFor(
      t,
      find.descendant(
        of: find.byKey(const Key('backupTile')),
        matching: find.text('Backed up today'),
      ),
    );
  });

  testWidgets('hiding balances does not flash the Home screen', (t) async {
    await t.runAsync(() async => TestLedger(db).expense(await cashId(), 5000));
    await start(t);
    await waitFor(t, find.byKey(const Key('quickActions')));
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byKey(const Key('hideBalance')));
      // The very next frame: nothing may disappear and pop back in.
      await t.pump();
      expect(find.byKey(const Key('quickActions')), findsOneWidget);
      expect(find.byKey(const Key('statSpent')), findsOneWidget);
      await t.pump(const Duration(milliseconds: 16));
      expect(find.byKey(const Key('quickActions')), findsOneWidget);
      expect(find.byKey(const Key('statSpent')), findsOneWidget);
    }
  });

  testWidgets('an encrypted backup asks for a passphrase', (t) async {
    await start(t);
    await openMore(t, 'backupTile');
    await t.tap(find.byKey(const Key('encryptSwitch')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('backupToFile')));
    await t.pumpAndSettle();

    await t.enterText(find.byKey(const Key('sheetTextField')), 'short');
    await t.pump();
    final done = find.byKey(const Key('sheetDone'));
    expect(t.widget<FilledButton>(done).onPressed, isNull, reason: '< 6');
    await t.enterText(find.byKey(const Key('sheetTextField')), 'chai-paratha');
    await t.pump();
    await t.tap(done);
    await waitFor(t, find.text('Backup saved'));
    final manifest = BackupArchive.manifestOf(files.saved.single.bytes);
    expect(manifest.encrypted, isTrue);
  });

  testWidgets('restore from a file: preview, replace, verified result', (
    t,
  ) async {
    // A backup from "another phone" with one account and one entry.
    final other = testDb();
    final otherBackups = BackupService(other, testReceiptStore())
      ..appVersion = (() async => '1.0.0+1')
      ..iterations = 1000;
    final bytes = (await t.runAsync(() async {
      final ledger = TestLedger(other);
      final bank = await ledger.account('Meezan Bank', opening: 1000000);
      await ledger.expense(bank, 25000);
      final file = await otherBackups.create();
      await other.close();
      return file.bytes;
    }))!;

    await start(t);
    await openMore(t, 'backupTile');
    files.next = (name: 'old-phone.kharcha', bytes: bytes);
    await reveal(t, find.byKey(const Key('restoreFromFile')));
    await t.tap(find.byKey(const Key('restoreFromFile')));
    await waitFor(t, find.byKey(const Key('restoreConfirm')));
    expect(find.text('Replace my data'), findsOneWidget);
    expect(find.text('v1.0.0+1'), findsOneWidget);

    await t.tap(find.byKey(const Key('restoreConfirm')));
    await waitFor(t, find.byKey(const Key('restoreDone')));
    expect(find.textContaining('integrity check'), findsOneWidget);

    final balances = (await t.runAsync(() => db.accountsDao.balances()))!;
    expect(
      {for (final b in balances) b.account.name: b.balanceMinor},
      {'Cash': 0, 'Meezan Bank': 975000},
    );
    // The safety copy of the old data was kept on this phone.
    final kept = (await t.runAsync(
      () => getIt<BackupService>().deviceBackups(),
    ))!;
    expect(kept, hasLength(1));
  });

  testWidgets('a file that is not a backup is refused with a reason', (
    t,
  ) async {
    await start(t);
    await openMore(t, 'backupTile');
    files.next = (name: 'notes.txt', bytes: 'hello'.codeUnits);
    await reveal(t, find.byKey(const Key('restoreFromFile')));
    await t.tap(find.byKey(const Key('restoreFromFile')));
    await waitFor(t, find.byKey(const Key('restoreFailed')));
    expect(find.text("This isn't a Kharcha backup file."), findsOneWidget);
  });

  testWidgets('a file the picker can\'t open says what to do, on Restore '
      'and Import, instead of crashing (#224)', (t) async {
    const note =
        "Couldn't open that file. If it's in Google Drive or another app, "
        'download it to your phone first, then choose it again.';
    await start(t);
    await openMore(t, 'backupTile');
    files.pickError = const FileNotOpened('unknown_path');
    await reveal(t, find.byKey(const Key('restoreFromFile')));
    await t.tap(find.byKey(const Key('restoreFromFile')));
    await t.pumpAndSettle();
    expect(find.text(note), findsOneWidget);
    expect(find.byKey(const Key('restoreConfirm')), findsNothing);
    ScaffoldMessenger.of(
      t.element(find.byKey(const Key('restoreFromFile'))),
    ).removeCurrentSnackBar();
    await t.pumpAndSettle();

    await revealAndTap(t, find.byKey(const Key('importTile')));
    await t.tap(find.byKey(const Key('importChoose')));
    await t.pumpAndSettle();
    expect(find.text(note), findsOneWidget);
    expect(find.byType(ImportScreen), findsOneWidget);
    files.pickError = null;
  });

  testWidgets('Hysab Kytab import: preview, roles, report', (t) async {
    await start(t);
    await openMore(t, 'backupTile');
    await revealAndTap(t, find.byKey(const Key('importTile')));
    expect(find.byType(ImportScreen), findsOneWidget);
    files.next = (
      name: 'Hysab Kytab_ExportAll.xls',
      bytes: File('test/fixtures/import/hk_sample.xls').readAsBytesSync(),
    );
    await t.tap(find.byKey(const Key('importChoose')));
    await waitFor(t, find.byKey(const Key('importConfirm')));
    expect(find.text('11 new entries'), findsOneWidget);
    expect(find.text('2 rows need a look'), findsOneWidget);

    // Sami is suggested as a person; make Sami an account instead.
    await reveal(t, find.byKey(const Key('role-Sami')));
    await t.tap(
      find.descendant(
        of: find.byKey(const Key('role-Sami')),
        matching: find.text('Account'),
      ),
    );
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('importConfirm')));
    await waitFor(t, find.byKey(const Key('importDone')));
    final names = (await t.runAsync(
      () => db.accountsDao.balances(),
    ))!.map((b) => b.account.name).toSet();
    expect(names, {'Cash', 'Meezan Bank', 'Nayapay', 'Sami'});
    final people = (await t.runAsync(() => db.peopleDao.balances()))!;
    expect(people.map((p) => p.person.name), ['Mudassir Bhai']);
  });

  testWidgets('a Kharcha backup picked in Import offers Restore instead', (
    t,
  ) async {
    final other = testDb();
    final otherBackups = BackupService(other, testReceiptStore())
      ..appVersion = (() async => '1.0.0+1')
      ..iterations = 1000;
    final bytes = (await t.runAsync(() async {
      await TestLedger(other).account('Meezan Bank', opening: 1000000);
      final file = await otherBackups.create();
      await other.close();
      return file.bytes;
    }))!;
    await start(t);
    await openMore(t, 'backupTile');
    await revealAndTap(t, find.byKey(const Key('importTile')));
    files.next = (name: 'Kharcha 2026-12-24.kharcha', bytes: bytes);
    await t.tap(find.byKey(const Key('importChoose')));
    await waitFor(t, find.byKey(const Key('importRestoreInstead')));
    expect(find.textContaining('Kharcha backup'), findsOneWidget);
    // Not an import problem: no report, nothing to send.
    expect(find.byKey(const Key('sendFile')), findsNothing);
    expect((getIt<ImportIssues>() as RecordingImportIssues).sent, isEmpty);
    await t.tap(find.byKey(const Key('importRestoreInstead')));
    await waitFor(t, find.byKey(const Key('restoreConfirm')));
    expect(find.text('v1.0.0+1'), findsOneWidget);
  });

  testWidgets('a file that fails can be sent to the team, after asking', (
    t,
  ) async {
    await start(t);
    await openMore(t, 'backupTile');
    await revealAndTap(t, find.byKey(const Key('importTile')));
    files.next = (
      name: 'from HK team.xlsx',
      bytes: 'PK\x03\x04 junk'.codeUnits,
    );
    await t.tap(find.byKey(const Key('importChoose')));
    await waitFor(t, find.byKey(const Key('sendFileButton')));
    final sent = (getIt<ImportFiles>() as RecordingImportFiles).sent;
    // Cancel sends nothing.
    await t.tap(find.byKey(const Key('sendFileButton')));
    await waitFor(t, find.byKey(const Key('cancelAction')));
    expect(find.textContaining('names, amounts and notes'), findsOneWidget);
    await t.tap(find.byKey(const Key('cancelAction')));
    await t.pumpAndSettle();
    expect(sent, isEmpty);
    // Agreeing sends it once, and says so.
    await t.tap(find.byKey(const Key('sendFileButton')));
    await waitFor(t, find.byKey(const Key('confirmAction')));
    await t.tap(find.byKey(const Key('confirmAction')));
    await waitFor(t, find.textContaining('Thank you'));
    expect(sent.single.name, 'from HK team.xlsx');
    expect(find.byKey(const Key('sendFileButton')), findsNothing);
  });

  testWidgets('a Hysab Kytab backup (.db) gets a clear message, no crash', (
    t,
  ) async {
    // Owner report: picking "HK Backup ….db" showed the column mapper over
    // a crashed (grey) screen. Any build error fails this test.
    await start(t);
    await openMore(t, 'backupTile');
    await revealAndTap(t, find.byKey(const Key('importTile')));
    files.next = (
      name: 'HK Backup 2026-10-11 14-31-02.db',
      bytes: File('test/fixtures/golden/v2/kharcha.db').readAsBytesSync(),
    );
    await t.tap(find.byKey(const Key('importChoose')));
    await waitFor(t, find.byKey(const Key('importProblem')));
    expect(
      t.widget<Text>(find.byKey(const Key('importProblem'))).data,
      contains('backup (.db)'),
    );
    expect(find.byKey(const Key('mappingContinue')), findsNothing);
    expect(find.byKey(const Key('importChoose')), findsOneWidget);
  });

  testWidgets('a generic CSV goes through the column mapper', (t) async {
    await start(t);
    await openMore(t, 'backupTile');
    await revealAndTap(t, find.byKey(const Key('importTile')));
    files.next = (
      name: 'bank.csv',
      bytes:
          'Date,Description,Amount\n2026-09-01,Groceries,-1250.50\n'
                  '2026-09-02,Refund,300\n'
              .codeUnits,
    );
    await t.tap(find.byKey(const Key('importChoose')));
    await waitFor(t, find.byKey(const Key('mappingContinue')));
    expect(find.text('Match the columns'), findsOneWidget);
    await t.tap(find.byKey(const Key('mappingContinue')));
    await waitFor(t, find.byKey(const Key('importConfirm')));
    expect(find.text('2 new entries'), findsOneWidget);
    await t.tap(find.byKey(const Key('importConfirm')));
    await waitFor(t, find.byKey(const Key('importDone')));
    final cash = (await t.runAsync(() => db.accountsDao.balances()))!.single;
    expect(cash.balanceMinor, -125050 + 30000);
  });
}

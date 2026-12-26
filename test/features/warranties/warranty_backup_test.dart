import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/backup/data/backup_service.dart';
import 'package:khaata_digital/features/backup/domain/backup.dart';
import 'package:khaata_digital/features/transactions/data/receipt_store.dart';
import 'package:khaata_digital/features/transactions/data/transactions_repository_impl.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/warranties/data/warranties_repository_impl.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

import '../../helpers/test_db.dart';
import '../../helpers/test_receipts.dart';

/// One phone: its database, receipts folder, backups and warranties.
class _Phone {
  _Phone() : db = testDb(), receipts = testReceiptStore() {
    backups = BackupService(db, receipts)
      ..appVersion = (() async => 'test')
      ..iterations = 1000;
    transactions = TransactionsRepositoryImpl(db, receipts);
    warranties = WarrantiesRepositoryImpl(db, receipts);
  }

  final AppDatabase db;
  final ReceiptStore receipts;
  late final BackupService backups;
  late final TransactionsRepositoryImpl transactions;
  late final WarrantiesRepositoryImpl warranties;

  Future<String> sha(Attachment a) async => sha256
      .convert(await File(await receipts.pathOf(a.fileName)).readAsBytes())
      .toString();
}

/// Backups carry warranties: both tables, and the photo files of the ones
/// on their own (DECISIONS #202).
void main() {
  late _Phone old;
  late _Phone fresh;

  setUp(() {
    old = _Phone();
    fresh = _Phone();
  });
  tearDown(() async {
    await old.db.close();
    await fresh.db.close();
  });

  Future<void> fill(_Phone p) async {
    final cash = (await p.db.accountsDao.balances()).single.account.id;
    final fridge = await p.transactions.save(
      EntryDraft(
        type: TransactionType.expense,
        amount: Money.major(85000, Currency.pkr),
        occurredAt: DateTime.utc(2026, 12, 25, 10),
        accountId: cash,
        note: 'Fridge',
        newReceiptPaths: [
          fakeImage('bill.jpg', [7, 7, 7]),
        ],
      ),
    );
    await p.warranties.saveForTransaction(
      fridge,
      WarrantyDraft(
        item: 'Fridge',
        start: const CalendarDay(2026, 12, 25),
        months: 12,
        price: Money.major(85000, Currency.pkr),
      ),
    );
    await p.warranties.add(
      WarrantyDraft(
        item: 'Washing machine',
        shop: 'Al-Fatah',
        start: const CalendarDay(2025, 6, 1),
        months: 24,
        newPhotoPaths: [
          fakeImage('slip.jpg', [1, 2, 3, 4]),
        ],
      ),
    );
  }

  test('replace: warranties and their photos, byte for byte', () async {
    await fill(old);
    final file = await old.backups.create(passphrase: 'pass');
    expect(file.manifest.rowCounts['warranties'], 2);
    expect(file.manifest.rowCounts['warranty_photos'], 1);

    await fresh.backups.restore(
      file.bytes,
      mode: RestoreMode.replace,
      passphrase: 'pass',
    );
    final before = await old.warranties.watchAll().first;
    final after = await fresh.warranties.watchAll().first;
    expect(after.map((w) => (w.item, w.end, w.isLinked)), [
      for (final w in before) (w.item, w.end, w.isLinked),
    ]);
    final washer = after.firstWhere((w) => w.item == 'Washing machine');
    final oldWasher = before.firstWhere((w) => w.item == 'Washing machine');
    expect(
      await fresh.sha(washer.photos.single),
      await old.sha(oldWasher.photos.single),
    );
    final fridge = after.firstWhere((w) => w.item == 'Fridge');
    expect(fridge.photos, hasLength(1), reason: "the expense's receipt");
    expect(await fresh.sha(fridge.photos.single), isNotEmpty);
  });

  test('merge: adds them once, keeps the newer edit', () async {
    await fill(old);
    final file = await old.backups.create();
    await fresh.backups.restore(file.bytes, mode: RestoreMode.merge);
    await fresh.backups.restore(file.bytes, mode: RestoreMode.merge);
    final all = await fresh.warranties.watchAll().first;
    expect(all, hasLength(2), reason: 'merging twice adds nothing');
    expect(await fresh.db.select(fresh.db.warrantyPhotos).get(), hasLength(1));

    // An edit made here after the backup survives merging it again.
    final washer = all.firstWhere((w) => w.item == 'Washing machine');
    await fresh.warranties.update(
      washer.id,
      washer.toDraft().withItem('Washer (Haier)'),
    );
    await fresh.backups.restore(file.bytes, mode: RestoreMode.merge);
    expect(
      (await fresh.warranties.watchAll().first).map((w) => w.item),
      containsAll(['Fridge', 'Washer (Haier)']),
    );
    final photo =
        (await fresh.warranties.watchOne(washer.id).first)!.photos.single;
    expect(
      await File(await fresh.receipts.pathOf(photo.fileName)).exists(),
      isTrue,
    );
  });

  test('erase all data takes warranties and their photos too', () async {
    await fill(old);
    final photo = (await old.db.select(old.db.warrantyPhotos).get()).single;
    await old.backups.eraseAll();
    expect(await old.warranties.watchAll().first, isEmpty);
    expect(await old.db.select(old.db.warrantyPhotos).get(), isEmpty);
    expect(
      await File(await old.receipts.pathOf(photo.fileName)).exists(),
      isFalse,
    );
  });
}

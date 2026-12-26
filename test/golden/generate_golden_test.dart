@Tags(['golden-generator'])
library;

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';

import '../helpers/test_db.dart';
import 'golden_rows.dart';

/// One-shot generator for the **current** schema's golden database. Run
/// it once per schema version, then never again for that version:
///
///   KHARCHA_GENERATE_GOLDEN=1 flutter test test/golden/generate_golden_test.dart
///
/// Writes `test/fixtures/golden/v<schemaVersion>/kharcha.db` and refuses to
/// overwrite an existing fixture. expected.json is written by hand.
void main() {
  final enabled = Platform.environment['KHARCHA_GENERATE_GOLDEN'] == '1';

  test(
    'generate the golden database for the current schema',
    () async {
      final db = testDb();
      addTearDown(db.close);
      final salary = await seedGoldenRows(db);

      // v2: an imported entry is remembered by its source hash.
      await db
          .into(db.importHashes)
          .insert(
            ImportHashesCompanion.insert(
              hash: 'a' * 64,
              transactionId: Value(salary),
              importedAt: DateTime.utc(2026, 10, 6),
            ),
          );

      // v3: one thing still to pay, and one paid by the salary entry's
      // row (any live entry will do for the link).
      await db
          .into(db.plannedPayments)
          .insert(
            PlannedPaymentsCompanion.insert(
              title: 'Charity',
              amountMinor: 240000,
              currencyCode: 'PKR',
              dueOn: Value(DateTime.utc(2026, 10, 31)),
              // v5: open with a date, so it reminds.
              remind: const Value(true),
            ),
          );
      await db
          .into(db.plannedPayments)
          .insert(
            PlannedPaymentsCompanion.insert(
              title: 'School fee',
              amountMinor: 1500000,
              currencyCode: 'PKR',
              paidAt: Value(DateTime.utc(2026, 10, 5)),
              transactionId: Value(salary),
            ),
          );

      // v4: Rs 200 of Mudassir's Rs 700 written off, and a deleted
      // write-off that must not count.
      final mudassir = (await db.peopleDao.balances()).single.person.id;
      await db
          .into(db.writeOffs)
          .insert(
            WriteOffsCompanion.insert(
              personId: mudassir,
              amountMinor: 20000,
              currencyCode: 'PKR',
              occurredAt: DateTime.utc(2026, 11, 2),
              note: const Value('Gave up on the rest'),
            ),
          );
      await db
          .into(db.writeOffs)
          .insert(
            WriteOffsCompanion.insert(
              personId: mudassir,
              amountMinor: 50000,
              currencyCode: 'PKR',
              occurredAt: DateTime.utc(2026, 11, 3),
              deletedAt: Value(DateTime.utc(2026, 11, 3)),
            ),
          );

      // v5: I already owed Bilal Rs 300 before the app (a starting
      // balance: no account, no entry).
      await db.peopleDao.create(
        name: 'Bilal',
        openingMinor: -30000,
        openingCurrency: 'PKR',
      );

      // v6: one Rs 5,000 bill from Meezan Bank split across Grocery and
      // Home, plus a third part that was taken out (deleted, out of the
      // split).
      final meezan = (await db.accountsDao.balances())
          .firstWhere((b) => b.account.name == 'Meezan Bank')
          .account
          .id;
      final cat = {
        for (final c in await db.categoriesDao.active()) c.name: c.id,
      };
      for (final (rupees, name, deleted, group) in [
        (3000, 'Grocery', false, 'golden-split'),
        (2000, 'Home', false, 'golden-split'),
        (500, 'Medical', true, null),
      ]) {
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                type: TransactionType.expense,
                amountMinor: rupees * 100,
                currencyCode: 'PKR',
                accountId: meezan,
                categoryId: Value(cat[name]),
                occurredAt: DateTime.utc(2026, 11, 5, 9),
                note: const Value('Supermarket'),
                splitGroup: Value(group),
                deletedAt: Value(
                  deleted ? DateTime.utc(2026, 11, 5, 10) : null,
                ),
              ),
            );
      }

      // v7: a Rs 85,000 fridge from Meezan Bank with a 1-year warranty on
      // the expense, and a washing machine bought before the app with a
      // 2-year warranty, its price and one photo of the slip.
      final fridge = await db.transactionsDao.add(
        TransactionsCompanion.insert(
          type: TransactionType.expense,
          amountMinor: 8500000,
          currencyCode: 'PKR',
          accountId: meezan,
          categoryId: Value(cat['Home']),
          occurredAt: DateTime.utc(2026, 11, 10, 11),
          note: const Value('Fridge'),
        ),
      );
      await db.warrantiesDao.create(
        WarrantiesCompanion.insert(
          item: 'Fridge',
          startDate: DateTime.utc(2026, 11, 10),
          endDate: DateTime.utc(2027, 11, 10),
          months: const Value(12),
          priceMinor: const Value(8500000),
          currencyCode: const Value('PKR'),
          transactionId: Value(fridge),
        ),
      );
      final washer = await db.warrantiesDao.create(
        WarrantiesCompanion.insert(
          item: 'Washing machine',
          shop: const Value('Al-Fatah'),
          startDate: DateTime.utc(2025, 6, 1),
          endDate: DateTime.utc(2027, 6, 1),
          months: const Value(24),
          priceMinor: const Value(6500000),
          currencyCode: const Value('PKR'),
          note: const Value('Motor 10 years'),
        ),
      );
      await db.warrantiesDao.addPhoto(
        WarrantyPhotosCompanion.insert(
          warrantyId: washer,
          fileName: 'golden-slip.jpg',
          mime: 'image/jpeg',
          byteSize: 5,
          sha256: 'b' * 64,
        ),
      );

      final out = File('test/fixtures/golden/v${db.schemaVersion}/kharcha.db');
      expect(out.existsSync(), isFalse, reason: 'fixtures are frozen');
      out.parent.createSync(recursive: true);
      await db.customStatement("VACUUM INTO '${out.absolute.path}'");
    },
    skip: enabled ? false : 'set KHARCHA_GENERATE_GOLDEN=1 to generate',
  );
}

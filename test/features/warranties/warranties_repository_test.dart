import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

import '../../helpers/test_receipts.dart';
import '../../helpers/test_repos.dart';

/// Warranties in the database: their own photos as files beside receipts,
/// the expense's receipts when linked, and hidden with a deleted expense.
void main() {
  late TestRepos r;

  setUp(() => r = TestRepos());
  tearDown(() => r.close());

  WarrantyDraft draft({
    String item = 'Washing machine',
    int? months = 24,
    List<String> photos = const [],
    List<Attachment> kept = const [],
    Money? price,
  }) => WarrantyDraft(
    item: item,
    shop: 'Al-Fatah',
    start: const CalendarDay(2026, 6, 1),
    months: months,
    pickedEnd: months == null ? const CalendarDay(2027, 1, 1) : null,
    price: price,
    note: 'Motor 10 years',
    newPhotoPaths: photos,
    keptPhotos: kept,
  );

  Future<bool> onDisk(Attachment a) async =>
      File(await r.receipts.pathOf(a.fileName)).exists();

  Future<String> expense({List<String> receipts = const []}) async =>
      r.transactions.save(
        EntryDraft(
          type: TransactionType.expense,
          amount: Money.major(85000, Currency.pkr),
          occurredAt: DateTime.utc(2026, 12, 25, 10),
          accountId: await r.cashId(),
          categoryId: await r.categoryId('Home'),
          note: 'Fridge',
          newReceiptPaths: receipts,
        ),
      );

  test('a standalone one keeps its own photos, as files', () async {
    final id = await r.warranties.add(
      draft(
        photos: [
          fakeImage('slip.jpg'),
          fakeImage('card.jpg', [1, 2]),
        ],
        price: Money.major(65000, Currency.pkr),
      ),
    );
    final w = (await r.warranties.watchOne(id).first)!;
    expect(w.item, 'Washing machine');
    expect(w.shop, 'Al-Fatah');
    expect(w.end, const CalendarDay(2028, 6, 1));
    expect(w.months, 24);
    expect(w.price, Money.major(65000, Currency.pkr));
    expect(w.note, 'Motor 10 years');
    expect(w.isLinked, isFalse);
    expect(w.photos, hasLength(2));
    for (final p in w.photos) {
      expect(await onDisk(p), isTrue);
      expect(p.sha256, hasLength(64));
    }

    // Keep the first, drop the second, add a third.
    final [keep, drop] = w.photos;
    await r.warranties.update(
      id,
      draft(
        kept: [keep],
        photos: [
          fakeImage('box.jpg', [9]),
        ],
        months: null,
      ),
    );
    final after = (await r.warranties.watchOne(id).first)!;
    expect(after.months, isNull);
    expect(after.end, const CalendarDay(2027, 1, 1));
    expect(after.price, isNull, reason: 'price cleared');
    expect(after.photos.map((p) => p.id), contains(keep.id));
    expect(after.photos, hasLength(2));
    expect(await onDisk(drop), isFalse, reason: 'its file is gone');

    await r.warranties.remove(id);
    expect(await r.warranties.watchOne(id).first, isNull);
    for (final p in after.photos) {
      expect(await onDisk(p), isFalse);
    }
    expect(await r.db.select(r.db.warrantyPhotos).get(), isEmpty);
  });

  test('a bad image saves nothing', () async {
    await expectLater(
      r.warranties.add(draft(photos: [fakeImage('broken.jpg')])),
      throwsA(anything),
    );
    expect(await r.warranties.watchAll().first, isEmpty);
  });

  test('on an expense: its receipts are the photos; one per expense', () async {
    final tx = await expense(receipts: [fakeImage('bill.jpg')]);
    final id = await r.warranties.saveForTransaction(
      tx,
      draft(item: 'Fridge', months: 12, photos: [fakeImage('x.jpg')]),
    );
    final w = (await r.warranties.forTransaction(tx))!;
    expect(w.id, id);
    expect(w.isLinked, isTrue);
    expect(w.photos.single.fileName, endsWith('.jpg'));
    final receipts = await r.db.select(r.db.attachments).get();
    expect(w.photos.single.id, receipts.single.id, reason: 'not copied');
    expect(
      await r.db.select(r.db.warrantyPhotos).get(),
      isEmpty,
      reason: 'linked ones have no photos of their own',
    );

    // Saving again changes the same one.
    final again = await r.warranties.saveForTransaction(
      tx,
      draft(item: 'Fridge', months: 36),
    );
    expect(again, id);
    expect((await r.warranties.watchAll().first).single.months, 36);

    // Null takes it off; the expense and its receipt stay.
    expect(await r.warranties.saveForTransaction(tx, null), isNull);
    expect(await r.warranties.watchAll().first, isEmpty);
    expect(await r.db.select(r.db.attachments).get(), hasLength(1));
  });

  test('a deleted expense hides its warranty; undo brings it back', () async {
    final tx = await expense();
    await r.warranties.saveForTransaction(tx, draft(item: 'Fridge'));
    await r.warranties.add(draft(item: 'Iron'));
    expect((await r.warranties.watchAll().first), hasLength(2));

    await r.transactions.delete(tx);
    expect((await r.warranties.watchAll().first).map((w) => w.item), ['Iron']);
    final linked = (await r.warranties.forTransaction(tx))!;
    expect(await r.warranties.watchOne(linked.id).first, isNull);

    await r.transactions.restore(tx);
    expect((await r.warranties.watchAll().first), hasLength(2));
  });

  test('editing a linked one keeps its link and photos', () async {
    final tx = await expense(receipts: [fakeImage('bill.jpg')]);
    final id = (await r.warranties.saveForTransaction(
      tx,
      draft(item: 'Fridge', months: 12),
    ))!;
    await r.warranties.update(
      id,
      draft(item: 'Fridge (Haier)', months: 24, photos: [fakeImage('y.jpg')]),
    );
    final w = (await r.warranties.watchOne(id).first)!;
    expect(w.item, 'Fridge (Haier)');
    expect(w.transactionId, tx);
    expect(w.photos, hasLength(1), reason: 'still the receipt only');
    expect(await r.db.select(r.db.warrantyPhotos).get(), isEmpty);
  });

  test('the soonest end comes first', () async {
    await r.warranties.add(draft(item: 'Later', months: 36));
    await r.warranties.add(draft(item: 'Sooner', months: 6));
    expect((await r.warranties.watchAll().first).map((w) => w.item), [
      'Sooner',
      'Later',
    ]);
  });
}

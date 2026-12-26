import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/db/app_database.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../transactions/data/receipt_store.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../domain/warranty.dart';
import 'warranties_dao.dart';

@LazySingleton(as: WarrantiesRepository)
class WarrantiesRepositoryImpl implements WarrantiesRepository {
  WarrantiesRepositoryImpl(this._db, this._receipts);

  final AppDatabase _db;
  final ReceiptStore _receipts;

  WarrantiesDao get _dao => _db.warrantiesDao;

  @override
  Stream<List<Warranty>> watchAll() => _dao.watchLive().asyncMap(_withPhotos);

  @override
  Stream<Warranty?> watchOne(String id) => _dao
      .watchLiveOne(id)
      .asyncMap(
        (row) async => row == null ? null : (await _withPhotos([row])).single,
      );

  @override
  Future<Warranty?> forTransaction(String transactionId) async {
    final row = await _dao.forTransaction(transactionId);
    return row == null ? null : (await _withPhotos([row])).single;
  }

  /// Linked ones show their expense's receipts; the rest their own photos.
  Future<List<Warranty>> _withPhotos(List<WarrantyRow> rows) async {
    final receipts = await _db.attachmentsDao.forTransactions({
      for (final r in rows) ?r.transactionId,
    });
    final own = await _dao.photosFor([
      for (final r in rows)
        if (r.transactionId == null) r.id,
    ]);
    return [
      for (final r in rows)
        _toDomain(
          r,
          r.transactionId == null
              ? [for (final p in own[r.id] ?? const []) _photo(p)]
              : (receipts[r.transactionId] ?? const []).map(_receipt).toList(),
        ),
    ];
  }

  static Warranty _toDomain(WarrantyRow r, List<Attachment> photos) => Warranty(
    id: r.id,
    item: r.item,
    shop: r.shop,
    start: CalendarDay.fromStorage(r.startDate),
    end: CalendarDay.fromStorage(r.endDate),
    months: r.months,
    price: r.priceMinor == null || r.currencyCode == null
        ? null
        : Money(r.priceMinor!, Currency.of(r.currencyCode!)),
    transactionId: r.transactionId,
    note: r.note,
    photos: photos,
  );

  static Attachment _photo(WarrantyPhotoRow p) => Attachment(
    id: p.id,
    fileName: p.fileName,
    mime: p.mime,
    byteSize: p.byteSize,
    sha256: p.sha256,
  );

  static Attachment _receipt(AttachmentRow a) => Attachment(
    id: a.id,
    fileName: a.fileName,
    mime: a.mime,
    byteSize: a.byteSize,
    sha256: a.sha256,
  );

  static WarrantiesCompanion _row(WarrantyDraft d, {String? transactionId}) {
    final item = d.item.trim();
    if (item.isEmpty) throw ArgumentError.value(d.item, 'item', 'empty');
    final end = d.end;
    if (end.isBefore(d.start)) {
      throw ArgumentError.value(end, 'end', 'before the start');
    }
    final price = d.price;
    final shop = d.shop?.trim();
    return WarrantiesCompanion(
      item: Value(item.length > 80 ? item.substring(0, 80) : item),
      shop: Value(shop == null || shop.isEmpty ? null : shop),
      startDate: Value(d.start.toStorage()),
      endDate: Value(end.toStorage()),
      months: Value(d.months),
      priceMinor: Value(price != null && price.isPositive ? price.minor : null),
      currencyCode: Value(
        price != null && price.isPositive ? price.currency.code : null,
      ),
      transactionId: Value(transactionId),
      note: Value(d.note.trim()),
    );
  }

  @override
  Future<String> add(WarrantyDraft draft) async {
    final row = _row(draft);
    return _withStoredPhotos(draft, (stored) async {
      final id = await _dao.create(row);
      await _addPhotos(id, stored);
      return id;
    });
  }

  @override
  Future<void> update(String id, WarrantyDraft draft) async {
    final existing = await _dao.byId(id);
    if (existing == null) return;
    final linked = existing.transactionId;
    final row = _row(draft, transactionId: linked);
    final removed = <WarrantyPhotoRow>[];
    await _withStoredPhotos(linked == null ? draft : _noPhotos(draft), (
      stored,
    ) async {
      await _dao.change(id, row);
      if (linked == null) {
        removed.addAll(
          await _dao.removePhotosExcept(id, {
            for (final p in draft.keptPhotos) p.id,
          }),
        );
        await _addPhotos(id, stored);
      }
      return id;
    });
    for (final p in removed) {
      await _receipts.delete(p.fileName);
    }
  }

  /// Linked warranties take their photos from the expense.
  static WarrantyDraft _noPhotos(WarrantyDraft d) => WarrantyDraft(
    item: d.item,
    shop: d.shop,
    start: d.start,
    months: d.months,
    pickedEnd: d.pickedEnd,
    price: d.price,
    note: d.note,
  );

  @override
  Future<void> remove(String id) async {
    final photos = await _db.transaction(() => _dao.remove(id));
    for (final p in photos) {
      await _receipts.delete(p.fileName);
    }
  }

  @override
  Future<String?> saveForTransaction(
    String transactionId,
    WarrantyDraft? draft,
  ) async {
    final existing = await _dao.allForTransaction(transactionId);
    if (draft == null) {
      for (final w in existing) {
        await remove(w.id);
      }
      return null;
    }
    final row = _row(_noPhotos(draft), transactionId: transactionId);
    return _db.transaction(() async {
      if (existing.isEmpty) return _dao.create(row);
      final keep = existing.reduce(
        (a, b) => a.updatedAt.isAfter(b.updatedAt) ? a : b,
      );
      await _dao.change(keep.id, row);
      return keep.id;
    });
  }

  /// Compresses and writes new photos before touching the database, so a
  /// bad image never leaves a half-saved warranty; deletes them again if
  /// saving fails.
  Future<T> _withStoredPhotos<T>(
    WarrantyDraft draft,
    Future<T> Function(List<StoredReceipt> stored) save,
  ) async {
    final stored = <StoredReceipt>[];
    try {
      for (final path in draft.newPhotoPaths) {
        stored.add(await _receipts.store(path));
      }
      return await _db.transaction(() => save(stored));
    } catch (_) {
      for (final s in stored) {
        await _receipts.delete(s.fileName);
      }
      rethrow;
    }
  }

  Future<void> _addPhotos(String warrantyId, List<StoredReceipt> stored) async {
    for (final s in stored) {
      await _dao.addPhoto(
        WarrantyPhotosCompanion.insert(
          warrantyId: warrantyId,
          fileName: s.fileName,
          mime: s.mime,
          byteSize: s.byteSize,
          sha256: s.sha256,
        ),
      );
    }
  }
}

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/tables.dart';

part 'warranties_dao.g.dart';

@DriftAccessor(tables: [Warranties, WarrantyPhotos, Transactions])
class WarrantiesDao extends DatabaseAccessor<AppDatabase>
    with _$WarrantiesDaoMixin {
  WarrantiesDao(super.attachedDatabase);

  /// Standalone ones, and linked ones whose expense is still there,
  /// soonest end first.
  JoinedSelectStatement<HasResultSet, dynamic> _live() =>
      select(warranties).join([
          leftOuterJoin(
            transactions,
            transactions.id.equalsExp(warranties.transactionId),
          ),
        ])
        ..where(
          warranties.transactionId.isNull() | transactions.deletedAt.isNull(),
        )
        ..orderBy([
          OrderingTerm.asc(warranties.endDate),
          OrderingTerm.asc(warranties.createdAt),
        ]);

  Stream<List<WarrantyRow>> watchLive() =>
      _live().map((r) => r.readTable(warranties)).watch();

  Stream<WarrantyRow?> watchLiveOne(String id) =>
      (_live()..where(warranties.id.equals(id)))
          .map((r) => r.readTable(warranties))
          .watchSingleOrNull();

  /// The newest warranty on [transactionId] (a merged backup could bring a
  /// second one).
  Future<WarrantyRow?> forTransaction(String transactionId) =>
      (select(warranties)
            ..where((w) => w.transactionId.equals(transactionId))
            ..orderBy([(w) => OrderingTerm.desc(w.updatedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<WarrantyRow>> allForTransaction(String transactionId) => (select(
    warranties,
  )..where((w) => w.transactionId.equals(transactionId))).get();

  Future<WarrantyRow?> byId(String id) =>
      (select(warranties)..where((w) => w.id.equals(id))).getSingleOrNull();

  Future<String> create(WarrantiesCompanion row) async =>
      (await into(warranties).insertReturning(row)).id;

  Future<void> change(String id, WarrantiesCompanion row) =>
      (update(warranties)..where((w) => w.id.equals(id))).write(
        row.copyWith(updatedAt: Value(DateTime.now().toUtc())),
      );

  /// Deletes [id]; returns its photos so their files can go too.
  Future<List<WarrantyPhotoRow>> remove(String id) async {
    final photos = await (select(
      warrantyPhotos,
    )..where((p) => p.warrantyId.equals(id))).get();
    await (delete(warranties)..where((w) => w.id.equals(id))).go();
    return photos;
  }

  /// Own photos of each of [warrantyIds], oldest first.
  Future<Map<String, List<WarrantyPhotoRow>>> photosFor(
    Iterable<String> warrantyIds,
  ) async {
    final ids = warrantyIds.toSet();
    if (ids.isEmpty) return const {};
    final rows =
        await (select(warrantyPhotos)
              ..where((p) => p.warrantyId.isIn(ids))
              ..orderBy([(p) => OrderingTerm.asc(p.createdAt)]))
            .get();
    final out = <String, List<WarrantyPhotoRow>>{};
    for (final r in rows) {
      out.putIfAbsent(r.warrantyId, () => []).add(r);
    }
    return out;
  }

  Future<void> addPhoto(WarrantyPhotosCompanion row) =>
      into(warrantyPhotos).insert(row);

  /// Removes [warrantyId]'s photos whose ids are not in [keep]; returns
  /// them so their files can be deleted.
  Future<List<WarrantyPhotoRow>> removePhotosExcept(
    String warrantyId,
    Set<String> keep,
  ) async {
    final doomed =
        await (select(warrantyPhotos)..where(
              (p) => p.warrantyId.equals(warrantyId) & p.id.isNotIn(keep),
            ))
            .get();
    if (doomed.isNotEmpty) {
      await (delete(
        warrantyPhotos,
      )..where((p) => p.id.isIn(doomed.map((d) => d.id)))).go();
    }
    return doomed;
  }
}

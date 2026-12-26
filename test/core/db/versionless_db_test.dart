import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/features/categories/domain/category_seeds.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../drift/kharcha/generated/schema.dart';

/// A file with tables but no schema version opened as a new one and
/// crashed on its first index, at every start (Crashlytics, 1.1.0+20;
/// DECISIONS #207).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('versionless');
    file = File('${dir.path}/kharcha.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void forgetVersion() {
    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 0');
    raw.dispose();
  }

  Future<int> count(AppDatabase db, String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  test('a first start cut short starts afresh, seeded once', () async {
    var db = AppDatabase(NativeDatabase(file));
    await count(db, 'accounts');
    await db.close();
    forgetVersion();

    db = AppDatabase(NativeDatabase(file));
    expect(await count(db, 'accounts'), 1, reason: 'Cash, not two');
    expect(await count(db, 'categories'), CategorySeeds.all.length);
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).data.values,
      [db.schemaVersion],
    );
    await db.close();
  });

  test('entries are kept when only the version was lost', () async {
    var db = AppDatabase(NativeDatabase(file));
    final cash = (await db.accountsDao.balances()).single.account.id;
    await db.customStatement(
      'INSERT INTO people (id, created_at, updated_at, name) '
      "VALUES ('p1', 0, 0, 'Ali')",
    );
    expect(cash, isNotEmpty);
    await db.close();
    forgetVersion();

    db = AppDatabase(NativeDatabase(file));
    expect(await db.versionOfTables(), db.schemaVersion);
    expect(await count(db, 'people'), 1);
    expect(await count(db, 'accounts'), 1);
    await db.close();
  });

  test('an older file without its version is brought up to date', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(5);
    schema.rawDatabase
      ..execute(
        'INSERT INTO people (id, created_at, updated_at, name) '
        "VALUES ('p1', 0, 0, 'Ali')",
      )
      ..execute('PRAGMA user_version = 0');
    final db = AppDatabase(schema.newConnection());
    expect(await count(db, 'people'), 1);
    expect(await count(db, 'warranties'), 0, reason: 'v7 table added');
    // Every column and index of today's schema, e.g. v6's split_group.
    await verifier.migrateAndValidate(db, db.schemaVersion);
    await db.close();
  });
}

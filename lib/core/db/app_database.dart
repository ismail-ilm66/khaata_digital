import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:meta/meta.dart' show visibleForTesting;

import '../../features/to_pay/data/to_pay_dao.dart';
import '../../features/accounts/data/accounts_dao.dart';
import '../../features/accounts/domain/account_type.dart';
import '../../features/budgets/data/budgets_dao.dart';
import '../../features/categories/data/categories_dao.dart';
import '../../features/categories/domain/category_kind.dart';
import '../../features/people/data/people_dao.dart';
import '../../features/people/data/write_offs_dao.dart';
import '../../features/recurring/domain/recurrence.dart';
import '../../features/settings/data/settings_dao.dart';
import '../../features/transactions/data/attachments_dao.dart';
import '../../features/transactions/data/labels_dao.dart';
import '../../features/transactions/data/transactions_dao.dart';
import '../../features/transactions/domain/transaction_type.dart';
import '../../features/warranties/data/warranties_dao.dart';
import 'app_database.steps.dart';
import 'columns.dart';
import 'seed.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The Kharcha database (SQLite via Drift).
///
/// Schema changes: bump [schemaVersion], run
/// `dart run drift_dev make-migrations`, add the step to [migration], and
/// commit a new golden fixture (see `test/golden/README.md`).
@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    People,
    Transactions,
    Tags,
    TransactionTags,
    Events,
    TransactionEvents,
    Attachments,
    Budgets,
    RecurringRules,
    Settings,
    BackupMeta,
    ImportHashes,
    PlannedPayments,
    WriteOffs,
    Warranties,
    WarrantyPhotos,
  ],
  daos: [
    AccountsDao,
    CategoriesDao,
    PeopleDao,
    TransactionsDao,
    LabelsDao,
    AttachmentsDao,
    BudgetsDao,
    SettingsDao,
    ToPayDao,
    WriteOffsDao,
    WarrantiesDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database file.
  /// Shared across isolates so the background recurring job and the app
  /// never write to the file at the same time.
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'kharcha',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      if (await versionOfTables() case final found?) {
        await _recover(m, found);
        return;
      }
      await m.createAll();
      await seedDatabase(this);
    },
    onUpgrade: _upgrade,
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  /// A file with tables but no schema version: a first start cut short
  /// after creating them (drift records the version only once everything
  /// has run), or a copy put back without it. Creating over it failed on
  /// the first index, at every start (Crashlytics, 1.1.0+20; DECISIONS
  /// #207). With no entries it starts afresh; otherwise it's brought up
  /// from the version its tables show, and anything missing is added.
  Future<void> _recover(Migrator m, int found) async {
    if (await _holdsNothing()) {
      final tables = await customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%'",
      ).get();
      for (final t in tables) {
        await customStatement(
          'DROP TABLE IF EXISTS "${t.read<String>('name')}"',
        );
      }
      await m.createAll();
      await seedDatabase(this);
      return;
    }
    if (found < schemaVersion) await _upgrade(m, found, schemaVersion);
    final existing = {
      for (final r in await customSelect(
        'SELECT name FROM sqlite_master',
      ).get())
        r.read<String>('name'),
    };
    for (final e in allSchemaEntities) {
      if (e is TableInfo) {
        await m.createTable(e); // IF NOT EXISTS
      } else if (e is Index && !existing.contains(e.entityName)) {
        await m.createIndex(e);
      }
    }
  }

  /// The schema version a file's tables show, or null when it has none
  /// (a new file). Each version left a mark: a table or a column.
  @visibleForTesting
  Future<int?> versionOfTables() async {
    final tables = {
      for (final r in await customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      ).get())
        r.read<String>('name'),
    };
    if (!tables.contains('accounts')) return null;
    Future<bool> has(String table, String column) async =>
        tables.contains(table) &&
        (await customSelect(
          'PRAGMA table_info("$table")',
        ).get()).any((r) => r.read<String>('name') == column);
    if (tables.contains('warranties')) return 7;
    if (await has('transactions', 'split_group')) return 6;
    if (await has('people', 'opening_balance_minor')) return 5;
    if (tables.contains('write_offs')) return 4;
    if (tables.contains('planned_payments')) return 3;
    if (tables.contains('import_hashes')) return 2;
    return 1;
  }

  /// No entries and no people: nothing of the user's to keep.
  Future<bool> _holdsNothing() async {
    for (final t in ['transactions', 'people']) {
      final exists = await customSelect(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
        variables: [Variable.withString(t)],
      ).getSingleOrNull();
      if (exists == null) continue;
      final any = await customSelect('SELECT 1 FROM "$t" LIMIT 1').get();
      if (any.isNotEmpty) return false;
    }
    return true;
  }

  OnUpgrade get _upgrade => stepByStep(
    // v2: import idempotency (spec 3.3).
    from1To2: (m, schema) async {
      await m.createTable(schema.importHashes);
    },
    // v3: the "To pay" list.
    from2To3: (m, schema) async {
      await m.createTable(schema.plannedPayments);
    },
    // v4: bad debts — write-offs and forgiven debts.
    from3To4: (m, schema) async {
      await m.createTable(schema.writeOffs);
      await m.createIndex(schema.writeOffsPerson);
    },
    // v5: a person's starting balance; reminders for To pay.
    from4To5: (m, schema) async {
      await m.addColumn(schema.people, schema.people.openingBalanceMinor);
      await m.addColumn(schema.people, schema.people.openingCurrency);
      await m.addColumn(schema.plannedPayments, schema.plannedPayments.remind);
      // Open items that have a date were waiting for exactly this.
      await m.database.customStatement(
        'UPDATE planned_payments SET remind = 1 '
        'WHERE due_on IS NOT NULL AND paid_at IS NULL '
        'AND deleted_at IS NULL',
      );
    },
    // v6: one entry split across categories.
    from5To6: (m, schema) async {
      await m.addColumn(schema.transactions, schema.transactions.splitGroup);
      await m.createIndex(schema.transactionsSplitGroup);
    },
    // v7: warranties, with photos for those not on an expense.
    from6To7: (m, schema) async {
      await m.createTable(schema.warranties);
      await m.createIndex(schema.warrantiesTransaction);
      await m.createTable(schema.warrantyPhotos);
      await m.createIndex(schema.warrantyPhotosWarranty);
    },
  );

  /// Runs `PRAGMA integrity_check`; true when SQLite reports "ok".
  Future<bool> checkIntegrity() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    return rows.length == 1 && rows.single.data.values.single == 'ok';
  }
}

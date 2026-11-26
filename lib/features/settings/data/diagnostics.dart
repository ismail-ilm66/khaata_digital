import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../backup/data/backup_service.dart';
import '../../backup/presentation/backup_health.dart';
import '../../../core/config/app_config.dart';
import '../../../core/telemetry/telemetry.dart';
import '../domain/setting_key.dart';

/// The short, non-personal report attached to "Contact us" (spec 1.5
/// #12): app version, database health, last backup, why the last import
/// failed (if it did) and the anonymous usage id, so usage data can be
/// deleted on request (#153). No amounts, names or notes.
@lazySingleton
class Diagnostics {
  Diagnostics(this._backups, this._health, this._db, this._telemetry);

  final BackupService _backups;
  final BackupHealth _health;
  final AppDatabase _db;
  final Telemetry _telemetry;

  static String get supportEmail => AppConfig.supportEmail;

  Future<String> appVersion() => _backups.appVersion();

  Future<String> report() async {
    final last = await _backups.lastAt();
    final importError = await _db.settingsDao.read(SettingKey.lastImportError);
    final usageId = await _telemetry.installId();
    return [
      'Kharcha ${await appVersion()}',
      'Database: ${_health.databaseOk ? 'OK' : 'failed integrity check'} '
          '(schema ${_db.schemaVersion})',
      'Last backup: ${last?.toIso8601String() ?? 'never'}',
      'Device: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      if (importError.isNotEmpty) 'Last import error: $importError',
      if (usageId != null) 'Usage ID: $usageId',
    ].join('\n');
  }
}

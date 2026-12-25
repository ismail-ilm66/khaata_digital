import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/telemetry/setting_report.dart';
import '../../../core/telemetry/telemetry.dart';
import '../domain/setting_key.dart';
import '../domain/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  /// Without [telemetry] (the background isolate, tests) nothing is
  /// reported.
  SettingsRepositoryImpl(this._db, {Telemetry? telemetry})
    : _telemetry = telemetry;

  final AppDatabase _db;
  final Telemetry? _telemetry;

  @override
  Future<String> read(SettingKey key) => _db.settingsDao.read(key);

  /// A change the user made to a reported setting goes to Analytics as
  /// `setting_changed`, and updates the user property it describes
  /// (DECISIONS #196). Restores write the table directly, not through here.
  @override
  Future<void> write(SettingKey key, String value) async {
    final telemetry = _telemetry;
    final before = telemetry == null || settingReport(key, '') == null
        ? null
        : await _db.settingsDao.read(key);
    await _db.settingsDao.write(key, value);
    if (before == null || before == value) return;
    final report = settingReport(key, value)!;
    telemetry!.event('setting_changed', {
      'setting': key.storageKey,
      'value': report.value,
    });
    if (report.property != null) {
      telemetry.userProperty(report.property!, report.value);
    }
  }

  @override
  Stream<String> watch(SettingKey key) => _db.settingsDao.watch(key);
}

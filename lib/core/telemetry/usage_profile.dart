import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/settings/domain/setting_key.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../db/app_database.dart';
import 'setting_report.dart';
import 'telemetry.dart';

/// How much someone has recorded, in rough sizes. Analytics never sees
/// the records themselves.
typedef UsageCounts = ({
  int entries,
  int accounts,
  int people,
  int currencies,
  int budgets,
  int recurring,
  int toPay,
});

/// Who uses the app, for segmenting Analytics, and the milestones of a
/// new user (DECISIONS #196). User properties are the choices in
/// [settingReport] plus rough counts ("10-49" entries); milestones are
/// `first_entry`, `entries_10` and so on, once each per phone, with how
/// many days after the first open they came.
@lazySingleton
class UsageProfile {
  UsageProfile(this._db, this._settings, this._telemetry);

  final AppDatabase _db;
  final SettingsRepository _settings;
  final Telemetry _telemetry;

  /// Thresholds for each milestone, by name.
  static final Map<String, bool Function(UsageCounts)> milestones = {
    'first_entry': (c) => c.entries >= 1,
    'entries_10': (c) => c.entries >= 10,
    'entries_50': (c) => c.entries >= 50,
    'entries_100': (c) => c.entries >= 100,
    'entries_500': (c) => c.entries >= 500,
    'second_account': (c) => c.accounts >= 2,
    'first_person': (c) => c.people >= 1,
    'first_budget': (c) => c.budgets >= 1,
    'first_recurring': (c) => c.recurring >= 1,
    'first_to_pay': (c) => c.toPay >= 1,
  };

  Future<UsageCounts> counts() async {
    Future<int> count(String sql) async =>
        (await _db.customSelect(sql).getSingle()).read<int>('n');
    final r = await Future.wait([
      count('SELECT COUNT(*) AS n FROM transactions WHERE deleted_at IS NULL'),
      count('SELECT COUNT(*) AS n FROM accounts WHERE deleted_at IS NULL'),
      count('SELECT COUNT(*) AS n FROM people WHERE deleted_at IS NULL'),
      count(
        'SELECT COUNT(DISTINCT currency_code) AS n FROM accounts '
        'WHERE deleted_at IS NULL',
      ),
      count('SELECT COUNT(*) AS n FROM budgets'),
      count(
        'SELECT COUNT(*) AS n FROM recurring_rules WHERE deleted_at IS NULL',
      ),
      count(
        'SELECT COUNT(*) AS n FROM planned_payments WHERE deleted_at IS NULL',
      ),
    ]);
    return (
      entries: r[0],
      accounts: r[1],
      people: r[2],
      currencies: r[3],
      budgets: r[4],
      recurring: r[5],
      toPay: r[6],
    );
  }

  /// Sets every user property from the settings and counts: on start and
  /// when the app comes back, so existing users are described too.
  Future<void> refresh() async {
    try {
      for (final key in SettingKey.values) {
        final report = settingReport(key, await _settings.read(key));
        if (report?.property != null) {
          _telemetry.userProperty(report!.property!, report.value);
        }
      }
      final c = await counts();
      final days = await _daysSinceInstall();
      _telemetry
        ..userProperty('entries', entriesBucket(c.entries))
        ..userProperty('accounts', accountsBucket(c.accounts))
        ..userProperty('people', peopleBucket(c.people))
        ..userProperty('currencies', c.currencies > 1 ? '2+' : '1')
        ..userProperty('uses_budgets', _yes(c.budgets))
        ..userProperty('uses_recurring', _yes(c.recurring))
        ..userProperty('uses_to_pay', _yes(c.toPay))
        ..userProperty('install_age', days == null ? null : ageBucket(days));
      await checkMilestones(c);
    } catch (_) {
      // Analytics never gets in the way.
    }
  }

  /// Reports milestones newly reached. The first check on a phone, and
  /// any after a restore or import ([quietly]), only note what's already
  /// reached: those numbers weren't the user's doing just now.
  Future<void> checkMilestones([
    UsageCounts? known,
    bool quietly = false,
  ]) async {
    try {
      final c = known ?? await counts();
      final stored = await _settings.read(SettingKey.milestones);
      final reached = stored.isEmpty ? <String>{} : stored.split(',').toSet();
      final now = {
        for (final m in milestones.entries)
          if (m.value(c)) m.key,
      };
      final fresh = now.difference(reached);
      if (stored.isNotEmpty && fresh.isEmpty) return;
      if (stored.isNotEmpty && !quietly) {
        final days = await _daysSinceInstall();
        for (final m in milestones.keys.where(fresh.contains)) {
          _telemetry.event(m, {'days_since_install': ?days});
        }
      }
      // "-" marks the first check done, with nothing reached yet.
      await _settings.write(
        SettingKey.milestones,
        ({...reached, ...now, '-'}).join(','),
      );
      if (fresh.contains('entries_10') || fresh.contains('first_entry')) {
        _telemetry.userProperty('entries', entriesBucket(c.entries));
      }
    } catch (_) {}
  }

  /// [checkMilestones] after the save in progress; one that lands later
  /// is caught when the app next comes back.
  void checkSoon() => unawaited(Future<void>(checkMilestones));

  Future<int?> _daysSinceInstall() async {
    var first = int.tryParse(await _settings.read(SettingKey.firstOpened));
    if (first == null || first <= 0) {
      // Normally set by the reminders; with those off, from now.
      first = DateTime.now().millisecondsSinceEpoch;
      await _settings.write(SettingKey.firstOpened, '$first');
    }
    final at = DateTime.fromMillisecondsSinceEpoch(first);
    return DateTime.now().difference(at).inDays.clamp(0, 1 << 20);
  }

  static String _yes(int n) => n > 0 ? 'yes' : 'no';

  static String entriesBucket(int n) => switch (n) {
    0 => '0',
    < 10 => '1-9',
    < 50 => '10-49',
    < 200 => '50-199',
    < 1000 => '200-999',
    _ => '1000+',
  };

  static String accountsBucket(int n) => switch (n) {
    <= 1 => '1',
    <= 3 => '2-3',
    <= 6 => '4-6',
    _ => '7+',
  };

  static String peopleBucket(int n) => switch (n) {
    0 => '0',
    < 5 => '1-4',
    < 20 => '5-19',
    _ => '20+',
  };

  static String ageBucket(int days) => switch (days) {
    0 => 'day 0',
    < 7 => 'week 1',
    < 30 => 'month 1',
    < 90 => 'months 2-3',
    _ => 'months 4+',
  };
}

import '../../features/settings/domain/setting_key.dart';

/// What Analytics may learn of a setting (DECISIONS #196): a short value
/// for the `setting_changed` event and, for the ones that describe a
/// user, the user property it sets. Null for settings that are never
/// reported: the PIN and lock state, the name on statements, the Drive
/// account, timestamps and bookkeeping.
({String value, String? property})? settingReport(
  SettingKey key,
  String stored,
) => switch (key) {
  SettingKey.currencyCode => (value: stored, property: 'home_currency'),
  SettingKey.monthStartDay => (value: stored, property: 'month_start'),
  SettingKey.themeMode => (value: stored, property: 'theme'),
  SettingKey.locale => (value: stored, property: 'app_language'),
  SettingKey.hideBalance => (value: stored, property: 'hide_balances'),
  SettingKey.lockEnabled => (value: stored, property: 'app_lock'),
  SettingKey.lockBiometric => (value: stored, property: null),
  SettingKey.lockAfter => (value: stored, property: null),
  SettingKey.urduDigits => (value: stored, property: null),
  SettingKey.haptics => (value: stored, property: null),
  SettingKey.autoBackup => (value: stored, property: 'auto_backup'),
  SettingKey.autoBackupWifiOnly => (value: stored, property: null),
  // Only whether Drive is connected, never the account.
  SettingKey.driveAccount => (
    value: stored.isEmpty ? 'disconnected' : 'connected',
    property: 'drive_backup',
  ),
  SettingKey.country => (
    value: stored.isEmpty ? 'auto' : stored,
    property: 'home_country',
  ),
  SettingKey.accountsByUse => (value: stored, property: null),
  SettingKey.dailyReminder => (value: stored, property: 'daily_reminder'),
  // Whether a time was picked, not the time.
  SettingKey.dailyReminderTime => (
    value: stored.isEmpty ? 'learned' : 'picked',
    property: null,
  ),
  SettingKey.netWorthLoans => (value: stored, property: 'net_worth_loans'),
  SettingKey.compactLists => (value: stored, property: 'compact_lists'),
  SettingKey.homeAccountsGrid => (
    value: stored == 'true' ? 'grid' : 'row',
    property: 'accounts_layout',
  ),
  _ => null,
};

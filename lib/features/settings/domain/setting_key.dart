/// Every key stored in the `settings` table, with its default value.
enum SettingKey {
  currencyCode('PKR'),
  monthStartDay('1'),
  themeMode('system'),
  locale('en'),

  /// "Hide balances": every start begins hidden; the eye on Home only
  /// shows them for the session (asking for the app lock when it's on).
  hideBalance('false'),
  lockEnabled('false'),

  /// PBKDF2 of the 4-digit PIN: "iterations:salt:hash" (base64). Device-only.
  lockPin(''),
  lockBiometric('false'),

  /// Seconds away before the app locks again (0 = immediately).
  lockAfter('30'),
  lockFailures('0'),

  /// Epoch millis until which PIN entry is paused after repeated misses.
  lockUntil('0'),
  urduDigits('false'),
  haptics('true'),

  /// First-run welcome finished (or skipped).
  onboardingDone('false'),
  lastAccountId(''),

  /// Weekly automatic backup (spec 3.4).
  autoBackup('false'),
  autoBackupWifiOnly('true'),

  /// The Google account backups go to; empty when Drive isn't connected.
  driveAccount(''),

  /// Country code for the bank / wallet list; empty = detect from the
  /// phone.
  country(''),

  /// The how-to tour on Home was shown (finished or skipped).
  tourDone('false'),

  /// Accounts listed most-used first (true) or in the user's drag order.
  accountsByUse('true'),
  categoriesByUse('true'),

  /// Why the last import failed ("UTC time · step · rule"), for the
  /// "Contact us" report; empty once an import succeeds. Device-only.
  lastImportError(''),

  /// When the rating prompt may show next (epoch millis), or "never" once
  /// the user chose to rate (DECISIONS #155).
  ratingNextAsk('0'),

  /// When the "update available" sheet may show next (epoch millis),
  /// DECISIONS #162. Device-only.
  updateNextAsk('0'),

  /// Reminders to add spending (DECISIONS #165): on, and the time picked
  /// in Settings (minutes of the day), empty = learned from the user.
  dailyReminder('true'),
  dailyReminderTime(''),

  /// When the app first ran on this phone (epoch millis), for the
  /// reminders before anything is added. Device-only.
  firstOpened('0'),

  /// Notification permission was asked after a first save. Device-only.
  notificationsAsked('false'),

  /// The user's name on a person's shared statement (DECISIONS #178);
  /// empty = "you".
  reportName(''),

  /// Net worth counts loans both ways: what people owe you, less what you
  /// owe them (DECISIONS #185).
  netWorthLoans('false'),

  /// Home's accounts as a two-column grid instead of a scrolling row
  /// (DECISIONS #194).
  homeAccountsGrid('false'),

  /// Home's sections, their order and the quick actions shown (DECISIONS
  /// #204): JSON, see `HomeLayout`; empty = the standard layout.
  homeLayout(''),

  /// Smaller entry rows, so more fit on screen (#216). Off by default.
  compactLists('false'),

  /// Home's summary card: today's green, or the deep green with In and
  /// Out in columns (#226). See `HomeCardStyle`.
  homeCardStyle('green'),

  /// The Arrange Home spotlight has been shown, or the first-run tour
  /// (which has that step) was (DECISIONS #204).
  arrangeIntroDone('false'),

  /// Usage milestones already reported (first entry, 10th…), comma
  /// separated; empty until the first check on this phone (DECISIONS
  /// #196). Device-only.
  milestones(''),

  /// Messages sent from Send feedback, to see replies (DECISIONS #197):
  /// JSON, see `FeedbackThread`. Restored with a backup.
  feedbackThreads(''),

  /// A random key for this install's messages, only so a sender can be
  /// blocked (#197); made on first send.
  feedbackSender(''),

  /// When recent messages were sent (epoch millis, comma separated), for
  /// the limits on new ones. Device-only.
  feedbackSentAt('');

  const SettingKey(this.defaultValue);

  final String defaultValue;

  /// Column value in the `settings` table.
  String get storageKey => switch (this) {
    currencyCode => 'currency_code',
    monthStartDay => 'month_start_day',
    themeMode => 'theme',
    locale => 'locale',
    hideBalance => 'hide_balance',
    lockEnabled => 'lock_enabled',
    lockPin => 'lock_pin',
    lockBiometric => 'lock_biometric',
    lockAfter => 'lock_after',
    lockFailures => 'lock_failures',
    lockUntil => 'lock_until',
    urduDigits => 'urdu_digits',
    haptics => 'haptics',
    onboardingDone => 'onboarding_done',
    lastAccountId => 'last_account_id',
    autoBackup => 'auto_backup',
    autoBackupWifiOnly => 'auto_backup_wifi_only',
    driveAccount => 'drive_account',
    country => 'country',
    tourDone => 'tour_done',
    accountsByUse => 'accounts_by_use',
    categoriesByUse => 'categories_by_use',
    lastImportError => 'last_import_error',
    ratingNextAsk => 'rating_next_ask',
    updateNextAsk => 'update_next_ask',
    dailyReminder => 'daily_reminder',
    dailyReminderTime => 'daily_reminder_time',
    firstOpened => 'first_opened',
    notificationsAsked => 'notifications_asked',
    reportName => 'report_name',
    netWorthLoans => 'net_worth_loans',
    homeAccountsGrid => 'home_accounts_grid',
    homeLayout => 'home_layout',
    compactLists => 'compact_lists',
    homeCardStyle => 'home_card_style',
    // Renamed from arrange_intro_done: a 1.1.1 test build marked it
    // without showing anything.
    arrangeIntroDone => 'arrange_intro_shown',
    milestones => 'milestones',
    feedbackThreads => 'feedback_threads',
    feedbackSender => 'feedback_sender',
    feedbackSentAt => 'feedback_sent_at',
  };

  /// Settings that describe this phone, not the user's data: a restore
  /// never brings another phone's values over (no surprise PIN, no
  /// someone else's Google account).
  static const Set<SettingKey> deviceOnly = {
    lockEnabled,
    lockPin,
    lockBiometric,
    lockAfter,
    lockFailures,
    lockUntil,
    driveAccount,
    lastImportError,
    updateNextAsk,
    firstOpened,
    notificationsAsked,
    milestones,
    feedbackSentAt,
  };
}

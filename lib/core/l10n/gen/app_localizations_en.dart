// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kharcha';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navAdd => 'Add';

  @override
  String get navReports => 'Reports';

  @override
  String get navMore => 'More';

  @override
  String get addTransactionTitle => 'Add transaction';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get homeEmpty =>
      'Your month at a glance: balance, budgets and recent spending.';

  @override
  String get transactionsEmpty =>
      'Every expense, income and transfer, grouped by day.';

  @override
  String get reportsEmpty =>
      'Charts for any date range, with your full history.';

  @override
  String get addEmpty => 'Log an expense in three taps.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsHint => 'Reminders, currency, privacy, theme, language';

  @override
  String get settingsMoney => 'Money';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get backupAndData => 'Backup & data';

  @override
  String get yourData => 'Your data';

  @override
  String backedUpDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Backed up $days days ago',
      one: 'Backed up yesterday',
      zero: 'Backed up today',
    );
    return '$_temp0';
  }

  @override
  String budgetUsed(int pct) {
    return '$pct% used';
  }

  @override
  String get budgetUsedShort => 'used';

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets',
      one: '1 budget',
    );
    return '$_temp0';
  }

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeIncome => 'Income';

  @override
  String get typeTransfer => 'Transfer';

  @override
  String get actionLoan => 'Loan';

  @override
  String get actionInvest => 'Invest';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get clear => 'Clear';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get saved => 'Saved';

  @override
  String get deleted => 'Transaction deleted';

  @override
  String get noCategory => 'No category';

  @override
  String get category => 'Category';

  @override
  String get account => 'Account';

  @override
  String get fromAccount => 'From';

  @override
  String get toAccount => 'To';

  @override
  String get paidFrom => 'Paid from';

  @override
  String get receivedIn => 'Received in';

  @override
  String get whenLabel => 'When';

  @override
  String get otherDay => 'Other';

  @override
  String get pickDay => 'Pick a day';

  @override
  String get addMore => 'Add more';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get notePlaceholder => 'Add a note';

  @override
  String get tags => 'Tags';

  @override
  String get tagsHint => 'Comma separated, e.g. office, lunch';

  @override
  String get receipts => 'Receipts';

  @override
  String get addReceipt => 'Add receipt';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get receives => 'Receives';

  @override
  String rateLabel(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get problemAmount => 'Enter an amount';

  @override
  String get problemAccount => 'Choose an account';

  @override
  String get problemDestination => 'Choose where the money goes';

  @override
  String get problemSameAccount => 'Pick two different accounts';

  @override
  String get problemConversion => 'Enter the amount received';

  @override
  String get receiptFailed => 'Couldn\'t attach that image. Try another photo.';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Note, amount, category or tag';

  @override
  String get filterType => 'Type';

  @override
  String get filter => 'Filter';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get kindAll => 'All';

  @override
  String get kindExpenses => 'Expenses';

  @override
  String get kindTransfers => 'Transfers';

  @override
  String get noEntriesThisMonth => 'Nothing this month';

  @override
  String get noEntriesThisMonthBody =>
      'Entries you add for this month show up here.';

  @override
  String get showPeriod => 'Show';

  @override
  String get pickMonth => 'Pick a month…';

  @override
  String get filterAccount => 'Account';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterTag => 'Tag';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get noTransactionsBody => 'Tap + to log your first expense.';

  @override
  String get noMatches => 'Nothing matches';

  @override
  String get noMatchesBody => 'Try a different search or clear the filters.';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get transferTitle => 'Transfer';

  @override
  String get exchangeRate => 'Exchange rate';

  @override
  String get accounts => 'Accounts';

  @override
  String get addAccount => 'Add account';

  @override
  String get accountsAsGrid => 'Show as a grid';

  @override
  String get accountsAsRow => 'Show in a row';

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get accountName => 'Name';

  @override
  String get accountType => 'Type';

  @override
  String get currency => 'Currency';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get excludeFromTotal => 'Exclude from net worth';

  @override
  String get excludeFromTotalHint =>
      'For savings or money you don\'t spend from';

  @override
  String get archive => 'Archive';

  @override
  String get archived => 'Archived';

  @override
  String get restore => 'Restore';

  @override
  String get netWorth => 'Net worth';

  @override
  String get netWorthLoans => 'Include loans';

  @override
  String get netWorthLoansHint =>
      'What people owe you, minus what you owe them';

  @override
  String get custom => 'Custom';

  @override
  String get customHint => 'Any other bank, wallet or cash';

  @override
  String duplicateAccountName(String name) {
    return 'You already have an account called $name';
  }

  @override
  String get nameRequired => 'Give it a name';

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String get notInTotal => 'Not in total';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank';

  @override
  String get accountTypeWallet => 'Wallet';

  @override
  String get accountTypeCard => 'Card';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get chooseAccount => 'Choose an account';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get thisCycle => 'This month';

  @override
  String get income => 'Income';

  @override
  String get spent => 'Spent';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String spentIn(String period) {
    return 'Spent · $period';
  }

  @override
  String get gotIt => 'Got it';

  @override
  String get recent => 'Recent';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String overdueCount(int count) {
    return '$count overdue';
  }

  @override
  String get seeAll => 'See all';

  @override
  String get hideBalances => 'Hide balances';

  @override
  String get showBalances => 'Show balances';

  @override
  String get yourMoney => 'Your money';

  @override
  String get accountArchived => 'Account archived';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get saveIncome => 'Save income';

  @override
  String get saveTransfer => 'Save transfer';

  @override
  String get allCategories => 'All';

  @override
  String tagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String receiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts',
      one: '1 receipt',
    );
    return '$_temp0';
  }

  @override
  String get receipt => 'Receipt';

  @override
  String get budgets => 'Budgets';

  @override
  String get overallBudget => 'Overall';

  @override
  String get overallBudgetHint => 'Everything you spend this month';

  @override
  String get addBudget => 'Add budget';

  @override
  String get setBudget => 'Set a budget';

  @override
  String get editBudget => 'Edit budget';

  @override
  String get removeBudget => 'Remove budget';

  @override
  String get copyLastMonth => 'Copy last month';

  @override
  String copiedBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count budgets',
      one: 'Copied 1 budget',
      zero: 'Nothing to copy from last month',
    );
    return '$_temp0';
  }

  @override
  String get noBudgets => 'No budgets yet';

  @override
  String get noBudgetsBody =>
      'Set a limit for the month or for a category, and watch it fill as you spend.';

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetOver(String amount) {
    return '$amount over';
  }

  @override
  String get budgetLimit => 'Monthly limit';

  @override
  String get previousCycle => 'Previous month';

  @override
  String get nextCycle => 'Next month';

  @override
  String get people => 'People';

  @override
  String get youllReceive => 'You\'ll receive';

  @override
  String get youOwe => 'You owe';

  @override
  String get addPerson => 'Add person';

  @override
  String get personName => 'Name';

  @override
  String get person => 'Person';

  @override
  String get choosePerson => 'Choose a person';

  @override
  String get noPeople => 'No loans yet';

  @override
  String get noPeopleBody => 'Add someone you lend to or borrow from.';

  @override
  String get owesYou => 'Owes you';

  @override
  String get youOweThem => 'You owe';

  @override
  String get startingBalance => 'Starting balance';

  @override
  String get startingBalanceOptional => 'Starting balance (optional)';

  @override
  String get startingBalanceHint =>
      'Money you already owed each other before. It doesn\'t touch any account.';

  @override
  String get theyOweMe => 'They owe me';

  @override
  String get iOweThem => 'I owe them';

  @override
  String get owedYouBefore => 'Owed you';

  @override
  String get youOwedBefore => 'You owed';

  @override
  String get startingBalanceDeleted => 'Starting balance deleted';

  @override
  String get settled => 'Settled';

  @override
  String get iGave => 'I gave';

  @override
  String get iReceived => 'I received';

  @override
  String get settleUp => 'Settle up';

  @override
  String get typeUdhaar => 'Loan';

  @override
  String get saveUdhaar => 'Save loan';

  @override
  String duplicatePersonName(String name) {
    return '$name is already in your people';
  }

  @override
  String get removePerson => 'Remove person';

  @override
  String get personRemoved => 'Person removed';

  @override
  String get noLedger => 'No entries yet';

  @override
  String get noLedgerBody => 'Record money you gave or received.';

  @override
  String get problemPerson => 'Choose a person';

  @override
  String get problemCategory => 'Choose a category';

  @override
  String get repeat => 'Repeat';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get remindMe => 'Remind me';

  @override
  String get remindMeHint => 'A notification on the due date';

  @override
  String get recurring => 'Recurring';

  @override
  String get noRecurring => 'Nothing repeating yet';

  @override
  String get noRecurringBody =>
      'When adding an entry, tap Repeat to make it recur.';

  @override
  String nextOn(String date) {
    return 'Next: $date';
  }

  @override
  String get stopRepeating => 'Stop repeating';

  @override
  String get stoppedRepeating => 'Stopped repeating';

  @override
  String get reminderTitle => 'Due today';

  @override
  String get toPayReminderTitle => 'Due today · To pay';

  @override
  String get toPayRemindTooLate => 'This morning\'s reminder time has passed';

  @override
  String reminderBody(String what, String amount) {
    return '$what · $amount';
  }

  @override
  String get remindersSection => 'Reminders';

  @override
  String get dailyReminder => 'Remind me to add spending';

  @override
  String get dailyReminderHint => 'Only on days you haven\'t added anything';

  @override
  String get dailyReminderTime => 'Time';

  @override
  String get dailyReminderTimeLearned => 'Learned from when you usually add';

  @override
  String get dailyReminderTimeFixed => 'The same time every day';

  @override
  String get dailyReminderTimeTitle => 'Reminder time';

  @override
  String get dailyReminderAutomatic => 'Automatic';

  @override
  String dailyReminderAutomaticLearned(String time) {
    return 'Around $time, from when you usually add';
  }

  @override
  String dailyReminderAutomaticDefault(String time) {
    return '$time until it learns when you usually add';
  }

  @override
  String get dailyReminderPick => 'Pick a time…';

  @override
  String get notificationsOff => 'Notifications are off for Kharcha';

  @override
  String get notificationsOffHint =>
      'Your phone blocks them, so reminders can\'t show';

  @override
  String get allow => 'Allow';

  @override
  String get nudgeFirstTitle => 'Start with today';

  @override
  String get nudgeFirstBody =>
      'Add your first expense. It takes a few seconds.';

  @override
  String get nudgeDailyTitle => 'Anything spent today?';

  @override
  String get nudgeDailyBody => 'Add it now, before you forget.';

  @override
  String get nudgeDailyTitle2 => 'Today\'s spending';

  @override
  String get nudgeDailyBody2 => 'A quick entry keeps your budget right.';

  @override
  String nudgeLapsedTitle(String day) {
    return 'Nothing added since $day';
  }

  @override
  String get nudgeLapsedBody => 'Catch up in a minute: what did you spend?';

  @override
  String get nudgeLapsedTitle2 => 'Your budget misses you';

  @override
  String get nudgeLapsedBody2 =>
      'Add the week\'s spending to see where you stand.';

  @override
  String get nudgeLapsedTitle3 => 'Still tracking?';

  @override
  String get nudgeLapsedBody3 =>
      'Add what you spent, or turn these reminders off in Settings.';

  @override
  String get recurringEntry => 'Repeating payment';

  @override
  String get monthStart => 'Month starts on';

  @override
  String monthStartDay(int day) {
    return 'Day $day';
  }

  @override
  String get monthStartHint =>
      'When your month begins: a date, or the last working day';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get periodCustom => 'Custom';

  @override
  String get customRange => 'Custom range…';

  @override
  String get kindSpending => 'Spending';

  @override
  String get whereItWent => 'Where it went';

  @override
  String get whereItCameFrom => 'Where it came from';

  @override
  String moreCategories(int count) {
    return '$count more';
  }

  @override
  String get dayByDay => 'Day by day';

  @override
  String get monthByMonth => 'Month by month';

  @override
  String get yearByYear => 'Year by year';

  @override
  String avgPerDay(String amount) {
    return 'avg $amount a day';
  }

  @override
  String avgPerMonth(String amount) {
    return 'avg $amount a month';
  }

  @override
  String avgPerYear(String amount) {
    return 'avg $amount a year';
  }

  @override
  String changeVs(int pct, String period) {
    return '$pct% vs $period';
  }

  @override
  String sameAs(String period) {
    return 'Same as $period';
  }

  @override
  String get periodAll => 'All';

  @override
  String get allTime => 'All time';

  @override
  String get previousPeriod => 'Previous';

  @override
  String get nextPeriod => 'Next';

  @override
  String get balanceTrend => 'Balance';

  @override
  String get other => 'Other';

  @override
  String get noActivity => 'No activity in this period';

  @override
  String get noActivityBody => 'Try another period or clear the filters.';

  @override
  String get export => 'Export';

  @override
  String get exportScope => 'What to export';

  @override
  String get exportView => 'This view';

  @override
  String get exportAll => 'Everything';

  @override
  String get exportFormat => 'Format';

  @override
  String get formatExcel => 'Excel';

  @override
  String get formatCsv => 'CSV';

  @override
  String get share => 'Share';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String savedFile(String name) {
    return 'Saved $name';
  }

  @override
  String get exportFailed => 'Couldn\'t create the file. Try again.';

  @override
  String get exportHint =>
      'Same columns as Hysab Kytab, so you can import it back anytime.';

  @override
  String get exportAllSubtitle => 'Your full history as Excel or CSV';

  @override
  String get eraseAll => 'Erase all data';

  @override
  String get eraseAllHint => 'Start fresh, for example before importing again';

  @override
  String get eraseAllTitle => 'Erase all data?';

  @override
  String get eraseAllMessage =>
      'Every entry, account, person, budget and receipt on this phone is deleted and Kharcha starts fresh. Your settings stay. Back up first if you might want it back.';

  @override
  String get eraseAllConfirm => 'Erase everything';

  @override
  String get eraseAllDone => 'Everything was erased';

  @override
  String ofTotal(int percent) {
    return '$percent% of total';
  }

  @override
  String get exportEverything => 'Export everything';

  @override
  String get lastBackup => 'Last backup';

  @override
  String lastBackupAt(String date, String place) {
    return '$date · $place';
  }

  @override
  String get noBackupYet => 'No backup yet';

  @override
  String get noBackupBody =>
      'Back up now so a lost or reset phone never costs you your records.';

  @override
  String get placeFile => 'File';

  @override
  String get placeDrive => 'Google Drive';

  @override
  String get placeDevice => 'This phone';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupToFile => 'Save backup to a file';

  @override
  String get backupToFileHint =>
      'Keep it anywhere: Downloads, a USB drive, email';

  @override
  String get backupToDrive => 'Back up to Google Drive';

  @override
  String get backupToDriveHint =>
      'Into a “Kharcha Backups” folder in your own Drive';

  @override
  String get encryptBackup => 'Protect with a passphrase';

  @override
  String get encryptHint =>
      'AES-256. A forgotten passphrase can\'t be recovered.';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get passphraseHint => 'At least 6 characters';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupUploaded => 'Backed up to Google Drive';

  @override
  String get backupFailed =>
      'The backup didn\'t finish. Your data is unchanged; try again.';

  @override
  String get autoBackupSection => 'Automatic';

  @override
  String get autoBackup => 'Weekly backup';

  @override
  String get autoBackupHint =>
      'To Google Drive when connected, plus a copy on this phone';

  @override
  String get wifiOnly => 'Wi-Fi only';

  @override
  String get wifiOnlyHint => 'Don\'t use mobile data for Drive backups';

  @override
  String get driveConnect => 'Connect Google Drive';

  @override
  String get driveConnectHint => 'Kharcha can only see the backups it creates';

  @override
  String get driveDisconnect => 'Disconnect';

  @override
  String get driveUnavailable =>
      'Google Drive isn\'t set up in this build. File backups work everywhere.';

  @override
  String get driveFailed =>
      'Couldn\'t reach Google Drive. Check your connection and try again.';

  @override
  String get restoreSection => 'Restore';

  @override
  String get restoreFromFile => 'Restore from a file';

  @override
  String get restoreFromDrive => 'Restore from Google Drive';

  @override
  String get restoreFromDevice => 'Copies on this phone';

  @override
  String get restoreFromDeviceHint =>
      'Made automatically each week and before imports and restores';

  @override
  String get noBackupsFound => 'No backups found';

  @override
  String get restoreTitle => 'Restore';

  @override
  String get restoreMade => 'Made';

  @override
  String get restoreEntries => 'Entries';

  @override
  String get restoreDates => 'Dates';

  @override
  String get restoreApp => 'App version';

  @override
  String get encryptedBackup => 'Passphrase protected';

  @override
  String get restoreMode => 'How to restore';

  @override
  String get modeReplace => 'Replace';

  @override
  String get modeReplaceHint => 'This phone\'s data is replaced by the backup.';

  @override
  String get modeMerge => 'Merge';

  @override
  String get modeMergeHint =>
      'Keep this phone\'s data and add what\'s missing from the backup. Where both have the same entry, the newer edit wins.';

  @override
  String get restoreReplaceButton => 'Replace my data';

  @override
  String get restoreMergeButton => 'Merge into my data';

  @override
  String get safetyCopyNote =>
      'A copy of your current data is kept on this phone first.';

  @override
  String get restoring => 'Restoring…';

  @override
  String get restoreDone => 'Restore complete';

  @override
  String get restoreVerified =>
      'Every file matched its checksum and the database passed its integrity check.';

  @override
  String restoreSummary(int accounts, int entries, int receipts) {
    return '$accounts accounts · $entries entries · $receipts receipts';
  }

  @override
  String get failNotBackup => 'This isn\'t a Kharcha backup file.';

  @override
  String get failNewer =>
      'This backup is from a newer Kharcha. Update the app, then try again.';

  @override
  String get failPassphrase => 'That passphrase doesn\'t open this backup.';

  @override
  String get failDamaged =>
      'This backup is damaged: a checksum doesn\'t match. Your data is unchanged.';

  @override
  String get failIntegrity =>
      'The database in this backup is damaged. Your data is unchanged.';

  @override
  String get failConflict =>
      'Couldn\'t merge this backup. Your data is unchanged; try Replace instead.';

  @override
  String get importTitle => 'Import';

  @override
  String get importTile => 'Import from Hysab Kytab';

  @override
  String get importTileHint => 'Also Kharcha exports and other CSV files';

  @override
  String get importIntro =>
      'In Hysab Kytab, open More → Export → Export All, then choose that file here. Kharcha exports and CSV files from other apps work too.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get reading => 'Reading…';

  @override
  String get importUnreadable =>
      'Couldn\'t read this file. Choose an Excel (.xls, .xlsx) or CSV file.';

  @override
  String get importEmpty => 'No entries found in this file.';

  @override
  String get importBackupFile =>
      'This is an app backup (.db), which can\'t be imported. In Hysab Kytab, open More → Export → Export All to save an Excel file, then choose that file here.';

  @override
  String get importEncrypted =>
      'This file is password-protected. Open it in Excel or Google Sheets, save a copy without the password, then choose that copy here.';

  @override
  String get mapColumns => 'Match the columns';

  @override
  String get mapColumnsHint =>
      'Tell Kharcha which column holds what. Negative amounts are expenses unless there\'s a type column.';

  @override
  String get colAmount => 'Amount';

  @override
  String get colType => 'Type';

  @override
  String get notInFile => 'Not in file';

  @override
  String get dateOrder => 'Date order';

  @override
  String get defaultAccount => 'Account for rows without one';

  @override
  String get continueLabel => 'Continue';

  @override
  String get importReady => 'Ready to import';

  @override
  String importNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new entries',
      one: '1 new entry',
      zero: 'No new entries',
    );
    return '$_temp0';
  }

  @override
  String importAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already imported',
      one: '1 already imported',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows need a look',
      one: '1 row needs a look',
    );
    return '$_temp0';
  }

  @override
  String warnUnreadable(int row) {
    return 'Row $row: couldn\'t read the date or amount, so it\'s skipped';
  }

  @override
  String warnUnpaired(int row, String account) {
    return 'Row $row: a transfer with no matching row, kept as an adjustment on $account';
  }

  @override
  String warnZeroAmount(int row) {
    return 'Row $row: an amount of 0, so it\'s skipped';
  }

  @override
  String warnNoAccount(int row, String account) {
    return 'Row $row: no account name, so it\'s put in $account';
  }

  @override
  String warnNoDate(int row, String tag) {
    return 'Row $row: no date in the file, so it\'s on the day of the row above, tagged $tag';
  }

  @override
  String get tagDateMissing => 'Date missing';

  @override
  String get namesTitle => 'Accounts and people';

  @override
  String get namesHint =>
      'Hysab Kytab keeps people as accounts. Mark who\'s a person and their transfers become loans.';

  @override
  String get roleAccount => 'Account';

  @override
  String get rolePerson => 'Person';

  @override
  String get nameExisting => 'Already in Kharcha';

  @override
  String nameEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'Opening balance only',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'Import';

  @override
  String get importing => 'Importing…';

  @override
  String get importDone => 'Import complete';

  @override
  String get reportImported => 'Imported';

  @override
  String get reportDuplicates => 'Already there';

  @override
  String get reportSkipped => 'Not imported';

  @override
  String get reportAccounts => 'New accounts';

  @override
  String get reportPeople => 'New people';

  @override
  String get reportCategories => 'New categories';

  @override
  String skipBetweenPeople(int row) {
    return 'Row $row: a transfer between two people isn\'t imported';
  }

  @override
  String skipPersonAdjustment(int row) {
    return 'Row $row: an unpaired transfer on a person isn\'t imported';
  }

  @override
  String skipSameAccount(int row) {
    return 'Row $row: a transfer from an account to itself isn\'t imported';
  }

  @override
  String get importNothingNew =>
      'Everything in this file is already in Kharcha.';

  @override
  String get importFailed =>
      'The import didn\'t finish. Nothing was changed; try again.';

  @override
  String get backupNudgeTitle => 'Back up your data';

  @override
  String get backupNudgeNever => 'You haven\'t made a backup yet.';

  @override
  String backupNudgeDays(int days) {
    return 'Last backup $days days ago.';
  }

  @override
  String get integrityTitle => 'Your data needs attention';

  @override
  String get integrityBody =>
      'A safety check found damage. Restore from a backup to be safe.';

  @override
  String get monthStartLastWorking => 'Last working day';

  @override
  String get haptics => 'Haptics';

  @override
  String get hapticsHint => 'Gentle taps when you choose, save or delete';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockHint =>
      'A PIN, or your fingerprint or face, to open Kharcha';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get turnOnLock => 'Turn on app lock';

  @override
  String get choosePin => 'Choose a 4-digit PIN';

  @override
  String get confirmPin => 'Enter it again';

  @override
  String get pinMismatch => 'Those didn\'t match. Try again.';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get currentPin => 'Enter your current PIN';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String pinPaused(String time) {
    return 'Too many tries. Try again in $time.';
  }

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get forgotPinReason => 'Confirm it\'s you to turn off Kharcha\'s lock';

  @override
  String get lockTurnedOff =>
      'App lock is off. You can set a new PIN in More → App lock.';

  @override
  String get unlockReason => 'Unlock Kharcha';

  @override
  String get useBiometrics => 'Fingerprint or face';

  @override
  String get useBiometricsHint => 'Unlock without typing your PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get turnOffLock => 'Turn off app lock';

  @override
  String get lockAfter => 'Lock after';

  @override
  String get lockAfterHint => 'How long Kharcha can be in the background';

  @override
  String get lockImmediately => 'Immediately';

  @override
  String lockSeconds(int n) {
    return '$n seconds';
  }

  @override
  String lockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get lockIsOn => 'App lock is on';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get welcomeTitle => 'Know where your money goes';

  @override
  String get welcomeBody =>
      'Add an expense in seconds. Kharcha keeps the totals, budgets and reports.';

  @override
  String get promiseOffline => 'Works offline. No sign-up, ever.';

  @override
  String get promiseBackup => 'Backups to your phone or your own Google Drive';

  @override
  String get promisePayday => 'Budgets that follow your payday';

  @override
  String get promiseFree => 'Free, with no ads, ever';

  @override
  String get setupTitle => 'Make it yours';

  @override
  String get setupBody => 'You can change these anytime in More.';

  @override
  String get country => 'Country';

  @override
  String get countryHint =>
      'Shows your country\'s banks and wallets when you add an account';

  @override
  String get countryOther => 'Other / international';

  @override
  String get banksIn => 'Banks and wallets in';

  @override
  String get mostUsedFirst => 'Most used first';

  @override
  String get mostUsedFirstOn => 'Accounts you use most come first, on Home too';

  @override
  String get categoriesMostUsedOn =>
      'Categories you use most come first when you add an entry';

  @override
  String get mostUsedFirstOff => 'Your own order: drag the handles to arrange';

  @override
  String get yourOrder => 'Your order';

  @override
  String get toPay => 'To pay';

  @override
  String get toPayEmptyTitle => 'Nothing to pay';

  @override
  String get toPayEmptyBody =>
      'Add what you still have to pay, like charity, a bill or money you promised, so it doesn\'t slip your mind.';

  @override
  String get toPayAllDone => 'All paid. Nothing left on the list.';

  @override
  String get addToPay => 'Add something to pay';

  @override
  String get editToPay => 'To pay';

  @override
  String get toPayWhat => 'What for';

  @override
  String get toPayWhatHint => 'Charity, school fee, gift for Ali…';

  @override
  String get toPayWhatRequired => 'Say what it\'s for';

  @override
  String get amountLabel => 'Amount';

  @override
  String get noDueDate => 'No due date';

  @override
  String get dueToday => 'Due today';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String overdueSince(String date) {
    return 'Overdue since $date';
  }

  @override
  String get categoryLater => 'Category (optional)';

  @override
  String get stillToPay => 'Still to pay';

  @override
  String get pay => 'Pay';

  @override
  String get paid => 'Paid';

  @override
  String paidOn(String date) {
    return 'Paid $date';
  }

  @override
  String get markPaidNoEntry => 'Mark as paid, without adding an entry';

  @override
  String get toPayMarkedPaid => 'Marked as paid';

  @override
  String get markNotPaid => 'Back on the list';

  @override
  String get markNotPaidHint =>
      'Its entry stays; delete that separately if needed';

  @override
  String get deleteToPayTitle => 'Delete this?';

  @override
  String get deleteToPayBody =>
      'It comes off your To-pay list. Any entry already recorded for it stays.';

  @override
  String get homeCurrency => 'Currency';

  @override
  String get homeCurrencyHint => 'For totals and new accounts';

  @override
  String get extrasTitle => 'A couple of extras';

  @override
  String get extrasBody => 'Both are optional.';

  @override
  String get extrasImport => 'Coming from Hysab Kytab?';

  @override
  String get extrasImportHint => 'Bring your history in one go';

  @override
  String get extrasLock => 'Lock Kharcha with a PIN';

  @override
  String get extrasLockHint => 'Or your fingerprint or face';

  @override
  String get howToUse => 'How to use Kharcha';

  @override
  String tourProgress(int step, int total) {
    return '$step of $total';
  }

  @override
  String get tourAddTitle => 'Add an entry';

  @override
  String get tourAddBody =>
      'Tap + to record money you spend or earn, a transfer between your accounts, or a loan you give or get back.';

  @override
  String get tourSummaryTitle => 'Your month at a glance';

  @override
  String get tourSummaryBody =>
      'What you have, and this month\'s money in and out. Tap a figure to see what\'s behind it.';

  @override
  String get tourEyeTitle => 'Hide or show amounts';

  @override
  String get tourEyeBody =>
      'Tap the eye to hide balances from people around you. To always open with them hidden, turn on Hide balances in More.';

  @override
  String get tourAccountsTitle => 'Your accounts';

  @override
  String get tourAccountsBody =>
      'Cash, banks and wallets with their balances. Tap Accounts to add one or change it.';

  @override
  String get tourTransactionsBody =>
      'One month at a time, newest first. The arrows go to other months; the chips narrow it down, or search. Swipe an entry right to edit it, left to delete it.';

  @override
  String get tourReportsBody =>
      'Charts of where your money goes, for any month, year or dates you choose.';

  @override
  String get tourMoreBody =>
      'Budgets, People (loans), backups and settings. You can replay this tour from here anytime.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get startUsing => 'Start using Kharcha';

  @override
  String get categories => 'Categories';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryName => 'Name';

  @override
  String get categoryIcon => 'Icon';

  @override
  String get categoryArchived => 'Category archived';

  @override
  String duplicateCategoryName(String name) {
    return 'You already have a category called $name';
  }

  @override
  String get noCategories => 'No categories here yet';

  @override
  String get about => 'About';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get noAds =>
      'No ads, ever. Your data stays on your phone unless you back it up.';

  @override
  String get logosNotice =>
      'Bank and wallet logos belong to their owners and are used only to help you find your accounts. Kharcha isn\'t affiliated with any of them. If you represent one and would like its logo removed, contact us and we\'ll take it down.';

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get contactUs => 'Contact us';

  @override
  String get contactUsHint =>
      'Email us, with a short technical report attached';

  @override
  String get copyDiagnostics => 'Copy diagnostics';

  @override
  String get diagnosticsCopied =>
      'Diagnostics copied. Paste them into your message.';

  @override
  String get supportSubject => 'Kharcha support';

  @override
  String get hideBalancesHint => 'Always open with totals and balances hidden';

  @override
  String get copyDiagnosticsHint =>
      'A short technical report to paste into a message to us';

  @override
  String get noAccounts => 'No accounts yet. Add one to start recording.';

  @override
  String get bioFaceId => 'Face ID';

  @override
  String get bioTouchId => 'Touch ID';

  @override
  String get bioFace => 'Face unlock';

  @override
  String get bioFingerprint => 'Fingerprint';

  @override
  String offerBiometricTitle(String name) {
    return 'Use $name to unlock?';
  }

  @override
  String get offerBiometricBody =>
      'Quicker than typing your PIN. Your PIN still works.';

  @override
  String useBiometricNamed(String name) {
    return 'Use $name';
  }

  @override
  String get notNow => 'Not now';

  @override
  String enableBiometricReason(String name) {
    return 'Confirm to turn on $name for Kharcha';
  }

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyHint => 'What Kharcha stores, and where';

  @override
  String get showBalancesReason => 'Show your balances';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get deleteEntryBody =>
      'It comes off your balances and reports. You can undo right after.';

  @override
  String get searchPeople => 'Search people';

  @override
  String get sortLargest => 'Largest first';

  @override
  String get sortSmallest => 'Smallest first';

  @override
  String get sortName => 'Name A–Z';

  @override
  String get sortBy => 'Sort';

  @override
  String get nobodyOwesYou => 'Nobody owes you anything right now.';

  @override
  String get youOweNobody => 'You don\'t owe anyone right now.';

  @override
  String get noneSettled => 'No settled people yet.';

  @override
  String noPeopleMatch(String query) {
    return 'No one matches “$query”';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get split => 'Split';

  @override
  String get splitWith => 'Split with';

  @override
  String splitTitle(String amount) {
    return 'Split $amount';
  }

  @override
  String get splitHint =>
      'Your share is saved as an expense. Each person\'s share is saved as a loan you gave.';

  @override
  String get splitYou => 'You';

  @override
  String get splitEqually => 'Split equally';

  @override
  String splitLeft(String amount) {
    return '$amount still to split';
  }

  @override
  String splitOver(String amount) {
    return '$amount more than the bill';
  }

  @override
  String splitAddsUp(String amount) {
    return 'Adds up to $amount';
  }

  @override
  String get saveSplit => 'Save split';

  @override
  String settleAmount(String amount) {
    return 'Settle $amount';
  }

  @override
  String get theyPaidBack => 'They paid me back';

  @override
  String get theyPaidBackHint =>
      'Record the money you received, into one of your accounts';

  @override
  String get iPaidBack => 'I paid them back';

  @override
  String get iPaidBackHint =>
      'Record the money you gave, from one of your accounts';

  @override
  String get writeItOff => 'Write it off';

  @override
  String get writeItOffHint => 'They won\'t pay it back. No account changes.';

  @override
  String get theyLetItGo => 'They let it go';

  @override
  String get theyLetItGoHint =>
      'You don\'t owe it any more. No account changes.';

  @override
  String get writeOff => 'Write off';

  @override
  String writeOffBody(String name) {
    return '$name won\'t pay this back.';
  }

  @override
  String forgiveBody(String name) {
    return '$name let it go. You don\'t owe this any more.';
  }

  @override
  String get writeOffWhole => 'The whole balance. Lower it for part of it.';

  @override
  String writeOffTooMuch(String amount) {
    return 'Up to $amount';
  }

  @override
  String writeOffNoAccounts(String name) {
    return 'Your accounts stay as they are. This only closes what $name owes you, and it isn\'t counted as spending.';
  }

  @override
  String get forgiveNoAccounts =>
      'Your accounts stay as they are. It isn\'t counted as income.';

  @override
  String writeOffAction(String amount) {
    return 'Write off $amount';
  }

  @override
  String forgiveAction(String amount) {
    return 'Mark $amount forgiven';
  }

  @override
  String get writtenOff => 'Written off';

  @override
  String get forgiven => 'Forgiven';

  @override
  String get writeOffDeleted => 'Write-off deleted';

  @override
  String get forgivenToYou => 'Forgiven to you';

  @override
  String get updateTitle => 'Time to update Kharcha';

  @override
  String get updateBody =>
      'This version is no longer supported. Update to keep using Kharcha; everything you\'ve recorded stays on your phone.';

  @override
  String get updateNow => 'Update';

  @override
  String get shareApp => 'Share Kharcha';

  @override
  String get shareAppHint => 'Tell a friend';

  @override
  String shareAppText(String link) {
    return 'I keep track of my spending with Kharcha. It\'s free, works offline and has no ads: $link';
  }

  @override
  String get rateApp => 'Rate Kharcha';

  @override
  String get rateAppHint => 'On Google Play';

  @override
  String get moreApps => 'More apps from us';

  @override
  String get ratingTitle => 'Rate Kharcha on Google Play?';

  @override
  String get ratingBody =>
      'A rating helps other people find it. It takes a few seconds.';

  @override
  String get ratingRate => 'Rate it';

  @override
  String get ratingLater => 'Not now';

  @override
  String get chooseMonth => 'Choose a month';

  @override
  String get moneyIn => 'In';

  @override
  String get moneyOut => 'Out';

  @override
  String get accountBalance => 'Balance';

  @override
  String get moneyInThisMonth => 'In this month';

  @override
  String budgetOf(String amount) {
    return 'Budget $amount';
  }

  @override
  String get noBudgetYet => 'No budget this month';

  @override
  String get noOverallBudget => 'No overall budget';

  @override
  String leftThisMonth(String amount) {
    return '$amount left this month';
  }

  @override
  String overThisMonth(String amount) {
    return '$amount over this month';
  }

  @override
  String openedAt(String amount) {
    return 'Opened at $amount';
  }

  @override
  String get backToThisMonth => 'Back to this month';

  @override
  String toPayDue(String title, String date) {
    return '$title due $date';
  }

  @override
  String toPayWasDue(String title, String date) {
    return '$title was due $date';
  }

  @override
  String moreToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more',
      one: '+1 more',
    );
    return '$_temp0';
  }

  @override
  String toPayTotal(String amount) {
    return '$amount to pay';
  }

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortShortNewest => 'Newest';

  @override
  String get sortShortOldest => 'Oldest';

  @override
  String get sortShortLargest => 'Largest';

  @override
  String get sortShortSmallest => 'Smallest';

  @override
  String get splitCategories => 'Split categories';

  @override
  String get addCategoryLine => 'Add a category';

  @override
  String leftToAssign(String amount) {
    return '$amount left to assign';
  }

  @override
  String overTotal(String amount) {
    return '$amount more than the total';
  }

  @override
  String get problemSplit => 'The parts must add up to the total';

  @override
  String get toPersonLink => 'This is a person, not an account';

  @override
  String get toAccountLink => 'This is an account, not a person';

  @override
  String moveToPeople(String name) {
    return 'Move $name to People';
  }

  @override
  String moveToAccounts(String name) {
    return 'Move $name to Accounts';
  }

  @override
  String moveToPeopleIntro(String name) {
    return '$name leaves Accounts and joins People. Its entries become loans:';
  }

  @override
  String moveToPeopleJoins(String name) {
    return '$name leaves Accounts and joins the $name already in People. Its entries become loans:';
  }

  @override
  String moveToAccountsIntro(String name) {
    return '$name leaves People and becomes an account. Their loans become transfers:';
  }

  @override
  String convertTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return '$_temp0';
  }

  @override
  String convertLoansWith(String name) {
    return 'loans with $name';
  }

  @override
  String get convertStarting => 'Starting balance';

  @override
  String convertStartingOf(String name) {
    return '$name\'s starting balance';
  }

  @override
  String get convertStartingAccount => 'the account\'s starting balance';

  @override
  String convertPaidByCount(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paid by $name',
      one: '1 paid by $name',
    );
    return '$_temp0';
  }

  @override
  String get convertBorrowedSpent => 'borrowed, then spent';

  @override
  String convertCorrectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrections',
      one: '1 correction',
    );
    return '$_temp0';
  }

  @override
  String get convertWriteOffs => 'write-offs';

  @override
  String convertLoansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loans',
      one: '1 loan',
    );
    return '$_temp0';
  }

  @override
  String convertTransfersWith(String name) {
    return 'transfers with $name';
  }

  @override
  String convertWriteOffsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count write-offs',
      one: '1 write-off',
    );
    return '$_temp0';
  }

  @override
  String get convertCorrections => 'balance corrections';

  @override
  String convertThroughTitle(String name) {
    return 'Record what $name paid for you through:';
  }

  @override
  String convertThroughHint(String account) {
    return '$account\'s balance won\'t change: each is borrowed in, then spent.';
  }

  @override
  String get convertAccountType => 'Account type';

  @override
  String get convertAfter => 'After';

  @override
  String personOwesYou(String name, String amount) {
    return '$name owes you $amount';
  }

  @override
  String youOwePerson(String name, String amount) {
    return 'You owe $name $amount';
  }

  @override
  String personSettled(String name) {
    return '$name is settled';
  }

  @override
  String get convertBackupNote =>
      'A backup is saved on this phone first. Restore it to undo.';

  @override
  String convertBlockedRepeating(String name) {
    return 'Repeating entries use $name. Change or stop them first, in More → Recurring.';
  }

  @override
  String convertBlockedCurrencies(String name) {
    return '$name\'s amounts are in more than one currency, so this can\'t be done.';
  }

  @override
  String convertBlockedNoThrough(String currency, String name) {
    return 'There\'s no other $currency account to record what $name paid through. Add one first.';
  }

  @override
  String convertBlockedName(String name) {
    return 'An account called $name already exists. Rename one of them first.';
  }

  @override
  String convertDonePerson(String name) {
    return '$name is now in People';
  }

  @override
  String convertDoneAccount(String name) {
    return '$name is now an account';
  }

  @override
  String get convertFailed => 'Couldn\'t move it. Nothing was changed.';

  @override
  String get betweenPeople => 'Between people';

  @override
  String get transferChoose => 'Account or person';

  @override
  String transferOwesYou(String amount) {
    return 'Owes you $amount';
  }

  @override
  String transferYouOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String transferLoanReceived(String person, String amount, String account) {
    return 'Saved as a loan: $person paid you $amount into $account';
  }

  @override
  String transferLoanGiven(String person, String amount, String account) {
    return 'Saved as a loan: you gave $person $amount from $account';
  }

  @override
  String get swap => 'Swap';

  @override
  String get recordedThrough => 'Recorded through';

  @override
  String throughUnchanged(String account) {
    return 'Recorded through $account; its balance doesn\'t change.';
  }

  @override
  String paidForYou(String from, String to) {
    return '$from paid $to for you';
  }

  @override
  String paidForYouAmount(String from, String to, String amount) {
    return '$from paid $to $amount for you';
  }

  @override
  String owesYouAmount(String amount) {
    return 'owes you $amount';
  }

  @override
  String youOweAmount(String amount) {
    return 'you owe $amount';
  }

  @override
  String get problemSamePerson => 'Pick two different people';

  @override
  String paidForMe(String name) {
    return 'Paid $name for me';
  }

  @override
  String paidByForMe(String name) {
    return 'Paid by $name for me';
  }

  @override
  String deletePeopleTransferBody(String from, String to) {
    return 'This deletes both sides: $from paying $to.';
  }

  @override
  String splitPart(int index, int count) {
    return '$index of $count';
  }

  @override
  String splitAcross(int count) {
    return 'Split across $count categories';
  }

  @override
  String get deleteSplitTitle => 'Delete the whole split?';

  @override
  String deleteSplitBody(int count) {
    return 'All $count parts of this entry are deleted. You can undo it.';
  }

  @override
  String get splitIncomplete => 'Each line needs a category and an amount';

  @override
  String get updateAvailableTitle => 'A new version is ready';

  @override
  String get updateAvailableBody =>
      'Update Kharcha for the latest fixes and features. It downloads while you keep using the app.';

  @override
  String get updateDownloaded => 'Update downloaded';

  @override
  String get restart => 'Restart';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get languageBengali => 'বাংলা';

  @override
  String get shareReport => 'Share report';

  @override
  String shareReportHint(String name) {
    return 'A PDF statement of everything with $name';
  }

  @override
  String get reportPeriod => 'Period';

  @override
  String get reportThisWeek => 'This week';

  @override
  String get reportThisMonth => 'This month';

  @override
  String get reportLastMonth => 'Last month';

  @override
  String get reportLast3Months => 'Last 3 months';

  @override
  String get reportThisYear => 'This year';

  @override
  String get reportFrom => 'From';

  @override
  String get reportTo => 'To';

  @override
  String get reportYourName => 'Your name on the report (optional)';

  @override
  String reportEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get sharePdf => 'Share PDF';

  @override
  String get pdfStatement => 'Statement';

  @override
  String pdfMadeOn(String date) {
    return 'Made on $date';
  }

  @override
  String pdfBetween(String me, String name) {
    return 'Between $me and $name';
  }

  @override
  String get pdfBroughtForward => 'Brought forward';

  @override
  String pdfGivenTo(String name) {
    return 'Given to $name';
  }

  @override
  String pdfReceivedFrom(String name) {
    return 'Received from $name';
  }

  @override
  String get pdfDetails => 'Details';

  @override
  String get pdfGiven => 'Given';

  @override
  String get pdfReceived => 'Received';

  @override
  String get pdfBalance => 'Balance';

  @override
  String pdfOwesYou(String name) {
    return '$name owes you';
  }

  @override
  String pdfOwesMe(String name, String me) {
    return '$name owes $me';
  }

  @override
  String pdfYouOwe(String name) {
    return 'You owe $name';
  }

  @override
  String pdfMeOwes(String me, String name) {
    return '$me owes $name';
  }

  @override
  String get pdfMadeWith => 'Made with Kharcha';

  @override
  String get pdfPitch =>
      'Free expense and loan tracker. Get it on Google Play.';

  @override
  String get pdfScan => 'Scan to get Kharcha';

  @override
  String pdfPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String shareAccountHint(String name) {
    return 'A PDF statement of $name';
  }

  @override
  String get pdfAccountStatement => 'Account statement';

  @override
  String get pdfMoneyIn => 'Money in';

  @override
  String get pdfMoneyOut => 'Money out';

  @override
  String get closingBalance => 'Closing balance';

  @override
  String reportBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get sendFeedbackHint => 'Ideas, problems, requests';

  @override
  String get feedbackIntro =>
      'Ideas, problems, anything. We read every message.';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackProblem => 'Problem';

  @override
  String get feedbackMessageHint => 'What would make Kharcha better?';

  @override
  String get feedbackContact =>
      'Email or WhatsApp, if you\'d like a reply (optional)';

  @override
  String get feedbackWhatsSent =>
      'Sent with the app version and your phone\'s system version, nothing else.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackEmail => 'Email us instead';

  @override
  String get feedbackThanks =>
      'Thanks! Our reply will show in More → Your messages.';

  @override
  String get feedbackQueued => 'Saved. It will send when you\'re online.';

  @override
  String get feedbackFailed => 'Couldn\'t send it. Try again, or email us.';

  @override
  String get feedbackTooMany =>
      'You\'ve sent a few messages already. Please try again a little later.';

  @override
  String get feedbackDuplicate => 'You\'ve already sent this message.';

  @override
  String get yourMessages => 'Your messages';

  @override
  String get yourMessagesHint => 'Replies from the Kharcha team';

  @override
  String get yourMessagesNew => 'The team replied';

  @override
  String get kharchaTeam => 'Kharcha team';

  @override
  String get teamReplied => 'The Kharcha team replied';

  @override
  String get messageUpdated => 'There\'s an update on your message';

  @override
  String get openMessages => 'Open';

  @override
  String get messageYou => 'You';

  @override
  String get stepSent => 'Sent';

  @override
  String get stepSeen => 'Seen';

  @override
  String get stepReplied => 'Replied';

  @override
  String get stepFixed => 'Fixed';

  @override
  String get stepAdded => 'Added';

  @override
  String get stepDone => 'Done';

  @override
  String get stepClosed => 'Closed';

  @override
  String get replyAction => 'Reply';

  @override
  String get replyHint => 'Write a reply…';

  @override
  String get replyFull =>
      'This conversation is full. Send a new message from Send feedback.';

  @override
  String get replyTooSoon => 'Please wait a few seconds before replying again.';

  @override
  String get replyRefused => 'Couldn\'t send your reply.';

  @override
  String get noMessages => 'No messages yet';

  @override
  String get noMessagesBody =>
      'Send us an idea or a problem from More → Send feedback, and our replies will show here.';

  @override
  String feedbackSubject(String kind) {
    return 'Kharcha feedback: $kind';
  }

  @override
  String get sendFileTitle => 'Send us this file';

  @override
  String get sendFileBody =>
      'So we can see why it didn\'t import and fix it. Only you decide; nothing is sent unless you tap Send.';

  @override
  String get sendFileAction => 'Send';

  @override
  String get sendFileConfirmTitle => 'Send this file to the Kharcha team?';

  @override
  String get sendFileConfirmBody =>
      'The file has your entries: names, amounts and notes. Only the Kharcha team can open it. We use it only to fix this import, and delete it once it\'s fixed. To have it deleted sooner, write to us from Send feedback.';

  @override
  String get sendFileConfirm => 'Send file';

  @override
  String get sendFileSending => 'Sending…';

  @override
  String get sendFileSent =>
      'Sent. Thank you, we\'ll look at it and fix it in an update.';

  @override
  String get sendFileQueued => 'It will be sent when you\'re online.';

  @override
  String get sendFileTooLarge =>
      'This file is too big to send here (over 4 MB). Email it to us instead.';

  @override
  String get sendFileFailed =>
      'Couldn\'t send it. Check your internet and try again.';

  @override
  String get importKharchaBackup =>
      'This is a Kharcha backup. Backups are restored, not imported: restoring replaces what\'s in the app with the backup.';

  @override
  String get restoreThisBackup => 'Restore this backup';

  @override
  String get logo => 'Logo';

  @override
  String get logoFromName => 'From the name';

  @override
  String logoFromNameFound(String bank) {
    return '$bank · from the name';
  }

  @override
  String get logoNoneFound => 'No bank in the name: choose one';

  @override
  String get logoNone => 'No logo';

  @override
  String get logoPhoto => 'Your picture';

  @override
  String get logoChoosePhoto => 'Choose from photos';

  @override
  String get logoOtherCountries => 'Other countries';

  @override
  String get logoPhotoFailed => 'Couldn\'t use that picture. Try another one.';

  @override
  String get warranties => 'Warranties';

  @override
  String get warranty => 'Warranty';

  @override
  String get warrantyNone => 'None';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get warrantyPickEnd => 'Pick end date';

  @override
  String get warrantyItem => 'Item';

  @override
  String get warrantyItemHint => 'Fridge, phone, AC…';

  @override
  String get warrantyItemRequired => 'Name the item';

  @override
  String warrantyEndsRemind(String date) {
    return 'Ends $date · we\'ll remind you 30 and 7 days before';
  }

  @override
  String warrantyEnds(String date) {
    return 'Ends $date';
  }

  @override
  String warrantyEndedOn(String date) {
    return 'Ended $date';
  }

  @override
  String get warrantyEnded => 'Ended';

  @override
  String get warrantyEndsToday => 'Ends today';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get warrantyEndingSoon => 'Ending soon';

  @override
  String get warrantyActive => 'Active';

  @override
  String warrantyUntil(String date) {
    return 'Until $date';
  }

  @override
  String get addWarranty => 'Add warranty';

  @override
  String get editWarranty => 'Edit warranty';

  @override
  String get warrantyShop => 'Shop';

  @override
  String get warrantyShopHint => 'Where you bought it (optional)';

  @override
  String get warrantyBoughtOn => 'Bought on';

  @override
  String get warrantyLength => 'Warranty length';

  @override
  String get warrantyPrice => 'Price (optional)';

  @override
  String get warrantyPhotos => 'Photos';

  @override
  String get warrantyPhotosHint => 'The slip and the warranty card';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get warrantiesEmptyTitle => 'No warranties yet';

  @override
  String get warrantiesEmptyBody =>
      'Keep each warranty\'s end date and slip here, and we\'ll remind you before it ends. You can also add one to an expense under Add more.';

  @override
  String get deleteWarrantyTitle => 'Delete this warranty?';

  @override
  String get deleteWarrantyBody => 'Its photos will be deleted too.';

  @override
  String get deleteLinkedWarrantyBody => 'The expense and its receipts stay.';

  @override
  String get warrantyDeleted => 'Warranty deleted';

  @override
  String warrantyReminderTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Warranty ends in $days days',
      one: 'Warranty ends tomorrow',
    );
    return '$_temp0';
  }

  @override
  String warrantyReminderBody(String item, String date) {
    return '$item · ends $date';
  }

  @override
  String warrantyEndingCount(int count) {
    return '$count ending soon';
  }

  @override
  String get warrantyFromExpenseHint =>
      'Photos come from the expense\'s receipts.';

  @override
  String get arrangeHome => 'Arrange Home';

  @override
  String get arrangeHomeHint => 'Drag a section by its handle, or hide it';

  @override
  String get homeHide => 'Hide';

  @override
  String homeMove(String section) {
    return 'Move $section';
  }

  @override
  String get addToHome => 'Add to Home';

  @override
  String get homeAllShown => 'Everything is on Home.';

  @override
  String get homeReset => 'Reset';

  @override
  String get homeSectionSummary => 'Net worth card';

  @override
  String get homeSectionQuickActions => 'Quick actions';

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String get warrantiesEndingSoon => 'Warranties ending soon';

  @override
  String get homeAboutSummary => 'Net worth, money in and out, budget';

  @override
  String get homeAboutQuickActions => 'Shortcuts to add an entry';

  @override
  String get homeAboutAccounts => 'Every account and its balance';

  @override
  String get homeAboutAttention =>
      'Budgets near their limit, bills to pay, udhaar';

  @override
  String get homeAboutRecent => 'Your latest entries';

  @override
  String get homeAboutSpending => 'The month\'s spending, biggest first';

  @override
  String get homeAboutPeople => 'Who owes you, whom you owe';

  @override
  String homeAboutWarranties(int days) {
    return 'Ending within $days days';
  }

  @override
  String get homeAboutToPay => 'What\'s still to pay, soonest first';

  @override
  String get homeAboutRecurring => 'The next repeating payments';

  @override
  String get homeAboutBudgets => 'Every category budget this month';

  @override
  String get homeSectionEmpty => 'Nothing here right now';

  @override
  String get quickActionsChoose => 'Choose';

  @override
  String quickActionsAtLeast(int count) {
    return 'Keep at least $count';
  }

  @override
  String get homeMoveHandle => 'Move';

  @override
  String get arrangeIntroTitle => 'New: arrange Home your way';

  @override
  String get arrangeIntroBody =>
      'Tap Arrange Home, or hold any section, to move sections, hide them, and add new ones like Spending, People and Warranties.';

  @override
  String get tryIt => 'Try it';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get duplicateEllipsis => 'Duplicate…';

  @override
  String get duplicateHint =>
      'Opens a copy, to change the date or anything else first';

  @override
  String duplicateNote(String date) {
    return 'A copy of the entry from $date';
  }

  @override
  String get addAgainToday => 'Add again today';

  @override
  String get addAgainTodayHint => 'Saves a copy dated today; you can undo it';

  @override
  String get addedAgain => 'Added again for today';

  @override
  String get compactLists => 'Compact lists';

  @override
  String get compactListsHint => 'Smaller rows, so more entries fit on screen';

  @override
  String get homeCard => 'Home card';

  @override
  String get homeCardGreen => 'Green';

  @override
  String get homeCardDeep => 'Deep green';

  @override
  String addToAccount(String account) {
    return 'Add to $account';
  }

  @override
  String get addHere => 'Add here';

  @override
  String get calculator => 'Calculator';

  @override
  String calculatorUse(String amount) {
    return 'Use $amount';
  }

  @override
  String get currencyCommon => 'Common';

  @override
  String get currencyAll => 'All currencies';

  @override
  String get fileNotOpened =>
      'Couldn\'t open that file. If it\'s in Google Drive or another app, download it to your phone first, then choose it again.';
}

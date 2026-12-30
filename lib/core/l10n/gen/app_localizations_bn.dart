// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'খরচা';

  @override
  String get greetingMorning => 'শুভ সকাল';

  @override
  String get greetingAfternoon => 'শুভ বিকাল';

  @override
  String get greetingEvening => 'শুভ সন্ধ্যা';

  @override
  String get navHome => 'হোম';

  @override
  String get navTransactions => 'লেনদেন';

  @override
  String get navAdd => 'যোগ করুন';

  @override
  String get navReports => 'রিপোর্ট';

  @override
  String get navMore => 'আরও';

  @override
  String get addTransactionTitle => 'লেনদেন যোগ করুন';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get themeSystem => 'সিস্টেম';

  @override
  String get themeLight => 'লাইট';

  @override
  String get themeDark => 'ডার্ক';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get homeEmpty =>
      'এক নজরে আপনার মাস: ব্যালেন্স, বাজেট আর সাম্প্রতিক খরচ।';

  @override
  String get transactionsEmpty =>
      'প্রতিটি খরচ, আয় আর ট্রান্সফার, দিন অনুযায়ী সাজানো।';

  @override
  String get reportsEmpty => 'যেকোনো তারিখের চার্ট, আপনার পুরো হিস্টরিসহ।';

  @override
  String get addEmpty => 'তিন ট্যাপে খরচ লিখুন।';

  @override
  String get settingsAppearance => 'চেহারা';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsHint => 'রিমাইন্ডার, মুদ্রা, প্রাইভেসি, থিম, ভাষা';

  @override
  String get settingsMoney => 'টাকা-পয়সা';

  @override
  String get settingsPrivacy => 'প্রাইভেসি';

  @override
  String get backupAndData => 'ব্যাকআপ ও ডেটা';

  @override
  String get yourData => 'আপনার ডেটা';

  @override
  String backedUpDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days দিন আগে ব্যাকআপ হয়েছে',
      one: 'গতকাল ব্যাকআপ হয়েছে',
      zero: 'আজ ব্যাকআপ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String budgetUsed(int pct) {
    return '$pct% খরচ হয়েছে';
  }

  @override
  String get budgetUsedShort => 'খরচ';

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বাজেট',
      one: '1টি বাজেট',
    );
    return '$_temp0';
  }

  @override
  String get typeExpense => 'খরচ';

  @override
  String get typeIncome => 'আয়';

  @override
  String get typeTransfer => 'ট্রান্সফার';

  @override
  String get actionLoan => 'ধার';

  @override
  String get actionInvest => 'বিনিয়োগ';

  @override
  String get save => 'সেভ করুন';

  @override
  String get done => 'সম্পন্ন';

  @override
  String get clear => 'মুছুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get undo => 'আনডু';

  @override
  String get edit => 'এডিট';

  @override
  String get delete => 'ডিলিট';

  @override
  String get saved => 'সেভ হয়েছে';

  @override
  String get deleted => 'লেনদেন ডিলিট হয়েছে';

  @override
  String get noCategory => 'কোনো ক্যাটাগরি নেই';

  @override
  String get category => 'ক্যাটাগরি';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String get fromAccount => 'কোথা থেকে';

  @override
  String get toAccount => 'কোথায়';

  @override
  String get paidFrom => 'কোন অ্যাকাউন্ট থেকে';

  @override
  String get receivedIn => 'কোন অ্যাকাউন্টে';

  @override
  String get whenLabel => 'কবে';

  @override
  String get otherDay => 'অন্য দিন';

  @override
  String get pickDay => 'দিন বাছুন';

  @override
  String get addMore => 'আরও যোগ করুন';

  @override
  String get date => 'তারিখ';

  @override
  String get note => 'নোট';

  @override
  String get notePlaceholder => 'নোট লিখুন';

  @override
  String get tags => 'ট্যাগ';

  @override
  String get tagsHint => 'কমা দিয়ে আলাদা করুন, যেমন অফিস, দুপুরের খাবার';

  @override
  String get receipts => 'রসিদ';

  @override
  String get addReceipt => 'রসিদ যোগ করুন';

  @override
  String get takePhoto => 'ছবি তুলুন';

  @override
  String get chooseFromGallery => 'গ্যালারি থেকে বাছুন';

  @override
  String get receives => 'পাবে';

  @override
  String rateLabel(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get problemAmount => 'টাকার পরিমাণ লিখুন';

  @override
  String get problemAccount => 'একটি অ্যাকাউন্ট বাছুন';

  @override
  String get problemDestination => 'টাকা কোথায় যাবে বাছুন';

  @override
  String get problemSameAccount => 'দুটি আলাদা অ্যাকাউন্ট বাছুন';

  @override
  String get problemConversion => 'কত টাকা পাওয়া গেল লিখুন';

  @override
  String get receiptFailed =>
      'ছবিটি যোগ করা গেল না। অন্য একটি ছবি দিয়ে চেষ্টা করুন।';

  @override
  String get search => 'খুঁজুন';

  @override
  String get searchHint => 'নোট, পরিমাণ, ক্যাটাগরি বা ট্যাগ';

  @override
  String get filterType => 'ধরন';

  @override
  String get filter => 'ফিল্টার';

  @override
  String get clearFilters => 'ফিল্টার মুছুন';

  @override
  String get kindAll => 'সব';

  @override
  String get kindExpenses => 'খরচ';

  @override
  String get kindTransfers => 'ট্রান্সফার';

  @override
  String get noEntriesThisMonth => 'এ মাসে কিছু নেই';

  @override
  String get noEntriesThisMonthBody => 'এ মাসের জন্য যা লিখবেন, এখানে দেখাবে।';

  @override
  String get showPeriod => 'দেখান';

  @override
  String get pickMonth => 'মাস বাছুন…';

  @override
  String get filterAccount => 'অ্যাকাউন্ট';

  @override
  String get filterCategory => 'ক্যাটাগরি';

  @override
  String get filterTag => 'ট্যাগ';

  @override
  String get noTransactions => 'এখনো কোনো লেনদেন নেই';

  @override
  String get noTransactionsBody => 'প্রথম খরচ লিখতে + চাপুন।';

  @override
  String get noMatches => 'কিছু পাওয়া যায়নি';

  @override
  String get noMatchesBody => 'অন্যভাবে খুঁজুন বা ফিল্টার মুছে দিন।';

  @override
  String get addTransaction => 'লেনদেন যোগ করুন';

  @override
  String get editTransaction => 'লেনদেন এডিট করুন';

  @override
  String get transferTitle => 'ট্রান্সফার';

  @override
  String get exchangeRate => 'বিনিময় হার';

  @override
  String get accounts => 'অ্যাকাউন্ট';

  @override
  String get addAccount => 'অ্যাকাউন্ট যোগ করুন';

  @override
  String get accountsAsGrid => 'গ্রিডে দেখান';

  @override
  String get accountsAsRow => 'এক সারিতে দেখান';

  @override
  String get newAccount => 'নতুন অ্যাকাউন্ট';

  @override
  String get editAccount => 'অ্যাকাউন্ট এডিট করুন';

  @override
  String get accountName => 'নাম';

  @override
  String get accountType => 'ধরন';

  @override
  String get currency => 'মুদ্রা';

  @override
  String get openingBalance => 'শুরুর ব্যালেন্স';

  @override
  String get excludeFromTotal => 'মোট সম্পদে ধরবেন না';

  @override
  String get excludeFromTotalHint => 'সঞ্চয় বা যে টাকা থেকে খরচ করেন না';

  @override
  String get archive => 'আর্কাইভ';

  @override
  String get archived => 'আর্কাইভ করা';

  @override
  String get restore => 'ফিরিয়ে আনুন';

  @override
  String get netWorth => 'মোট সম্পদ';

  @override
  String get netWorthLoans => 'ধার যোগ করুন';

  @override
  String get netWorthLoansHint =>
      'মানুষের কাছে যা পাবেন, যা দেবেন তা বাদ দিয়ে';

  @override
  String get custom => 'নিজের মতো';

  @override
  String get customHint => 'অন্য কোনো ব্যাংক, ওয়ালেট বা ক্যাশ';

  @override
  String duplicateAccountName(String name) {
    return '$name নামে আপনার একটি অ্যাকাউন্ট আগেই আছে';
  }

  @override
  String get nameRequired => 'একটি নাম দিন';

  @override
  String get invalidAmount => 'সঠিক পরিমাণ লিখুন';

  @override
  String get notInTotal => 'মোটে ধরা হয়নি';

  @override
  String get accountTypeCash => 'ক্যাশ';

  @override
  String get accountTypeBank => 'ব্যাংক';

  @override
  String get accountTypeWallet => 'ওয়ালেট';

  @override
  String get accountTypeCard => 'কার্ড';

  @override
  String get accountTypeSavings => 'সঞ্চয়';

  @override
  String get chooseAccount => 'অ্যাকাউন্ট বাছুন';

  @override
  String get chooseCategory => 'ক্যাটাগরি বাছুন';

  @override
  String get thisCycle => 'এই মাস';

  @override
  String get income => 'আয়';

  @override
  String get spent => 'খরচ';

  @override
  String get spentThisMonth => 'এ মাসের খরচ';

  @override
  String spentIn(String period) {
    return 'খরচ · $period';
  }

  @override
  String get gotIt => 'বুঝেছি';

  @override
  String get recent => 'সাম্প্রতিক';

  @override
  String get needsAttention => 'নজর দিন';

  @override
  String overdueCount(int count) {
    return '$countটির সময় পেরিয়ে গেছে';
  }

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get hideBalances => 'ব্যালেন্স লুকান';

  @override
  String get showBalances => 'ব্যালেন্স দেখান';

  @override
  String get yourMoney => 'আপনার টাকা';

  @override
  String get accountArchived => 'অ্যাকাউন্ট আর্কাইভ হয়েছে';

  @override
  String get saveExpense => 'খরচ সেভ করুন';

  @override
  String get saveIncome => 'আয় সেভ করুন';

  @override
  String get saveTransfer => 'ট্রান্সফার সেভ করুন';

  @override
  String get allCategories => 'সব';

  @override
  String tagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ট্যাগ',
      one: '1টি ট্যাগ',
    );
    return '$_temp0';
  }

  @override
  String receiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি রসিদ',
      one: '1টি রসিদ',
    );
    return '$_temp0';
  }

  @override
  String get receipt => 'রসিদ';

  @override
  String get budgets => 'বাজেট';

  @override
  String get overallBudget => 'সামগ্রিক';

  @override
  String get overallBudgetHint => 'এ মাসের সব খরচ';

  @override
  String get addBudget => 'বাজেট যোগ করুন';

  @override
  String get setBudget => 'বাজেট ঠিক করুন';

  @override
  String get editBudget => 'বাজেট এডিট করুন';

  @override
  String get removeBudget => 'বাজেট সরান';

  @override
  String get copyLastMonth => 'গত মাস থেকে কপি';

  @override
  String copiedBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বাজেট কপি হয়েছে',
      one: '1টি বাজেট কপি হয়েছে',
      zero: 'গত মাসে কপি করার মতো কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String get noBudgets => 'এখনো কোনো বাজেট নেই';

  @override
  String get noBudgetsBody =>
      'মাসের বা কোনো ক্যাটাগরির সীমা ঠিক করুন, আর খরচের সাথে সাথে সেটা ভরতে দেখুন।';

  @override
  String budgetLeft(String amount) {
    return '$amount বাকি';
  }

  @override
  String budgetOver(String amount) {
    return '$amount বেশি';
  }

  @override
  String get budgetLimit => 'মাসিক সীমা';

  @override
  String get previousCycle => 'আগের মাস';

  @override
  String get nextCycle => 'পরের মাস';

  @override
  String get people => 'লোকজন';

  @override
  String get youllReceive => 'আপনি পাবেন';

  @override
  String get youOwe => 'আপনি দেবেন';

  @override
  String get addPerson => 'ব্যক্তি যোগ করুন';

  @override
  String get personName => 'নাম';

  @override
  String get person => 'ব্যক্তি';

  @override
  String get choosePerson => 'একজনকে বাছুন';

  @override
  String get noPeople => 'এখনো কোনো ধার নেই';

  @override
  String get noPeopleBody =>
      'যাকে ধার দেন বা যার কাছ থেকে ধার নেন, তাকে যোগ করুন।';

  @override
  String get owesYou => 'আপনি পাবেন';

  @override
  String get youOweThem => 'আপনি দেবেন';

  @override
  String get startingBalance => 'শুরুর ব্যালেন্স';

  @override
  String get startingBalanceOptional => 'শুরুর ব্যালেন্স (ঐচ্ছিক)';

  @override
  String get startingBalanceHint =>
      'আগে থেকে একে অপরের কাছে যা পাওনা ছিল। এতে কোনো অ্যাকাউন্ট বদলায় না।';

  @override
  String get theyOweMe => 'আমি পাবো';

  @override
  String get iOweThem => 'আমি দেবো';

  @override
  String get owedYouBefore => 'আপনি পেতেন';

  @override
  String get youOwedBefore => 'আপনি দিতেন';

  @override
  String get startingBalanceDeleted => 'শুরুর ব্যালেন্স ডিলিট হয়েছে';

  @override
  String get settled => 'হিসাব মিটেছে';

  @override
  String get iGave => 'আমি দিয়েছি';

  @override
  String get iReceived => 'আমি পেয়েছি';

  @override
  String get settleUp => 'হিসাব মেটান';

  @override
  String get typeUdhaar => 'ধার';

  @override
  String get saveUdhaar => 'ধার সেভ করুন';

  @override
  String duplicatePersonName(String name) {
    return '$name আগে থেকেই আপনার লোকজনে আছেন';
  }

  @override
  String get removePerson => 'ব্যক্তি সরান';

  @override
  String get personRemoved => 'ব্যক্তিকে সরানো হয়েছে';

  @override
  String get noLedger => 'এখনো কিছু লেখা হয়নি';

  @override
  String get noLedgerBody => 'যে টাকা দিয়েছেন বা পেয়েছেন, লিখে রাখুন।';

  @override
  String get problemPerson => 'একজনকে বাছুন';

  @override
  String get problemCategory => 'ক্যাটাগরি বাছুন';

  @override
  String get repeat => 'রিপিট';

  @override
  String get repeatNever => 'কখনো না';

  @override
  String get repeatDaily => 'প্রতিদিন';

  @override
  String get repeatWeekly => 'প্রতি সপ্তাহে';

  @override
  String get repeatMonthly => 'প্রতি মাসে';

  @override
  String get repeatYearly => 'প্রতি বছর';

  @override
  String get remindMe => 'মনে করিয়ে দিন';

  @override
  String get remindMeHint => 'শেষ তারিখে একটি নোটিফিকেশন';

  @override
  String get recurring => 'নিয়মিত';

  @override
  String get noRecurring => 'এখনো কিছু রিপিট হচ্ছে না';

  @override
  String get noRecurringBody =>
      'কিছু লেখার সময় রিপিট চাপুন, তাহলে সেটা নিয়মিত হবে।';

  @override
  String nextOn(String date) {
    return 'পরেরটি: $date';
  }

  @override
  String get stopRepeating => 'রিপিট বন্ধ করুন';

  @override
  String get stoppedRepeating => 'রিপিট বন্ধ হয়েছে';

  @override
  String get reminderTitle => 'আজ দিতে হবে';

  @override
  String get toPayReminderTitle => 'আজ দিতে হবে · দেওয়ার তালিকা';

  @override
  String get toPayRemindTooLate => 'আজ সকালের রিমাইন্ডারের সময় পেরিয়ে গেছে';

  @override
  String reminderBody(String what, String amount) {
    return '$what · $amount';
  }

  @override
  String get remindersSection => 'রিমাইন্ডার';

  @override
  String get dailyReminder => 'খরচ লিখতে মনে করিয়ে দিন';

  @override
  String get dailyReminderHint => 'শুধু যেদিন কিছু লেখেননি';

  @override
  String get dailyReminderTime => 'সময়';

  @override
  String get dailyReminderTimeLearned => 'আপনি সাধারণত যখন লেখেন, সেই অনুযায়ী';

  @override
  String get dailyReminderTimeFixed => 'প্রতিদিন একই সময়ে';

  @override
  String get dailyReminderTimeTitle => 'রিমাইন্ডারের সময়';

  @override
  String get dailyReminderAutomatic => 'স্বয়ংক্রিয়';

  @override
  String dailyReminderAutomaticLearned(String time) {
    return 'প্রায় $time, আপনি সাধারণত যখন লেখেন সেই অনুযায়ী';
  }

  @override
  String dailyReminderAutomaticDefault(String time) {
    return '$time, যতক্ষণ না বোঝা যায় আপনি সাধারণত কখন লেখেন';
  }

  @override
  String get dailyReminderPick => 'সময় বাছুন…';

  @override
  String get notificationsOff => 'খরচার নোটিফিকেশন বন্ধ আছে';

  @override
  String get notificationsOffHint =>
      'আপনার ফোন এগুলো আটকে রাখছে, তাই রিমাইন্ডার দেখানো যাচ্ছে না';

  @override
  String get allow => 'চালু করুন';

  @override
  String get nudgeFirstTitle => 'আজ থেকেই শুরু করুন';

  @override
  String get nudgeFirstBody => 'প্রথম খরচটি লিখুন। কয়েক সেকেন্ড লাগবে।';

  @override
  String get nudgeDailyTitle => 'আজ কিছু খরচ হয়েছে?';

  @override
  String get nudgeDailyBody => 'ভুলে যাওয়ার আগে এখনই লিখে ফেলুন।';

  @override
  String get nudgeDailyTitle2 => 'আজকের খরচ';

  @override
  String get nudgeDailyBody2 => 'ছোট্ট একটি এন্ট্রিই আপনার বাজেট ঠিক রাখে।';

  @override
  String nudgeLapsedTitle(String day) {
    return '$day থেকে কিছু লেখা হয়নি';
  }

  @override
  String get nudgeLapsedBody => 'এক মিনিটে গুছিয়ে নিন: কী কী খরচ করলেন?';

  @override
  String get nudgeLapsedTitle2 => 'আপনার বাজেট আপনার অপেক্ষায়';

  @override
  String get nudgeLapsedBody2 =>
      'সপ্তাহের খরচ লিখুন, দেখুন কোথায় দাঁড়িয়ে আছেন।';

  @override
  String get nudgeLapsedTitle3 => 'এখনো হিসাব রাখছেন?';

  @override
  String get nudgeLapsedBody3 =>
      'যা খরচ করেছেন লিখুন, অথবা সেটিংসে এই রিমাইন্ডার বন্ধ করে দিন।';

  @override
  String get recurringEntry => 'নিয়মিত পেমেন্ট';

  @override
  String get monthStart => 'মাস শুরু হয়';

  @override
  String monthStartDay(int day) {
    return '$day তারিখে';
  }

  @override
  String get monthStartHint =>
      'আপনার মাস কবে শুরু: একটি তারিখ, বা শেষ কর্মদিবস';

  @override
  String get periodDay => 'দিন';

  @override
  String get periodWeek => 'সপ্তাহ';

  @override
  String get periodMonth => 'মাস';

  @override
  String get periodYear => 'বছর';

  @override
  String get periodCustom => 'নিজের মতো';

  @override
  String get customRange => 'নিজের তারিখ…';

  @override
  String get kindSpending => 'খরচ';

  @override
  String get whereItWent => 'টাকা কোথায় গেল';

  @override
  String get whereItCameFrom => 'টাকা কোথা থেকে এল';

  @override
  String moreCategories(int count) {
    return 'আরও $countটি';
  }

  @override
  String get dayByDay => 'দিন অনুযায়ী';

  @override
  String get monthByMonth => 'মাস অনুযায়ী';

  @override
  String get yearByYear => 'বছর অনুযায়ী';

  @override
  String avgPerDay(String amount) {
    return 'গড়ে দিনে $amount';
  }

  @override
  String avgPerMonth(String amount) {
    return 'গড়ে মাসে $amount';
  }

  @override
  String avgPerYear(String amount) {
    return 'গড়ে বছরে $amount';
  }

  @override
  String changeVs(int pct, String period) {
    return '$period-এর তুলনায় $pct%';
  }

  @override
  String sameAs(String period) {
    return '$period-এর সমান';
  }

  @override
  String get periodAll => 'সব';

  @override
  String get allTime => 'শুরু থেকে';

  @override
  String get previousPeriod => 'আগের';

  @override
  String get nextPeriod => 'পরের';

  @override
  String get balanceTrend => 'ব্যালেন্স';

  @override
  String get other => 'অন্যান্য';

  @override
  String get noActivity => 'এই সময়ে কোনো লেনদেন নেই';

  @override
  String get noActivityBody => 'অন্য সময় দেখুন বা ফিল্টার মুছে দিন।';

  @override
  String get export => 'এক্সপোর্ট';

  @override
  String get exportScope => 'কী এক্সপোর্ট করবেন';

  @override
  String get exportView => 'এই ভিউ';

  @override
  String get exportAll => 'সবকিছু';

  @override
  String get exportFormat => 'ফরম্যাট';

  @override
  String get formatExcel => 'Excel';

  @override
  String get formatCsv => 'CSV';

  @override
  String get share => 'শেয়ার করুন';

  @override
  String get saveToDevice => 'ফোনে সেভ করুন';

  @override
  String savedFile(String name) {
    return '$name সেভ হয়েছে';
  }

  @override
  String get exportFailed => 'ফাইলটি তৈরি করা গেল না। আবার চেষ্টা করুন।';

  @override
  String get exportHint =>
      'Hysab Kytab-এর মতো একই কলাম, তাই যেকোনো সময় আবার ইমপোর্ট করতে পারবেন।';

  @override
  String get exportAllSubtitle => 'আপনার পুরো হিস্টরি Excel বা CSV-তে';

  @override
  String get eraseAll => 'সব ডেটা মুছুন';

  @override
  String get eraseAllHint => 'নতুন করে শুরু করুন, যেমন আবার ইমপোর্টের আগে';

  @override
  String get eraseAllTitle => 'সব ডেটা মুছবেন?';

  @override
  String get eraseAllMessage =>
      'এই ফোন থেকে প্রতিটি এন্ট্রি, অ্যাকাউন্ট, ব্যক্তি, বাজেট ও রসিদ মুছে যাবে এবং খরচা নতুন করে শুরু হবে। আপনার সেটিংস থাকবে। পরে দরকার হতে পারে মনে হলে আগে ব্যাকআপ নিন।';

  @override
  String get eraseAllConfirm => 'সব মুছুন';

  @override
  String get eraseAllDone => 'সব মুছে ফেলা হয়েছে';

  @override
  String ofTotal(int percent) {
    return 'মোটের $percent%';
  }

  @override
  String get exportEverything => 'সবকিছু এক্সপোর্ট করুন';

  @override
  String get lastBackup => 'শেষ ব্যাকআপ';

  @override
  String lastBackupAt(String date, String place) {
    return '$date · $place';
  }

  @override
  String get noBackupYet => 'এখনো কোনো ব্যাকআপ নেই';

  @override
  String get noBackupBody =>
      'এখনই ব্যাকআপ নিন, যাতে ফোন হারালে বা রিসেট হলেও আপনার হিসাব না হারায়।';

  @override
  String get placeFile => 'ফাইল';

  @override
  String get placeDrive => 'Google Drive';

  @override
  String get placeDevice => 'এই ফোন';

  @override
  String get backupNow => 'এখনই ব্যাকআপ নিন';

  @override
  String get backupToFile => 'ফাইলে ব্যাকআপ সেভ করুন';

  @override
  String get backupToFileHint =>
      'যেখানে খুশি রাখুন: Downloads, USB ড্রাইভ, ইমেইল';

  @override
  String get backupToDrive => 'Google Drive-এ ব্যাকআপ';

  @override
  String get backupToDriveHint =>
      'আপনার নিজের Drive-এ “Kharcha Backups” ফোল্ডারে';

  @override
  String get encryptBackup => 'পাসফ্রেজ দিয়ে সুরক্ষিত করুন';

  @override
  String get encryptHint =>
      'AES-256। পাসফ্রেজ ভুলে গেলে আর ফেরত পাওয়া যাবে না।';

  @override
  String get passphrase => 'পাসফ্রেজ';

  @override
  String get passphraseHint => 'কমপক্ষে 6টি অক্ষর';

  @override
  String get backupSaved => 'ব্যাকআপ সেভ হয়েছে';

  @override
  String get backupUploaded => 'Google Drive-এ ব্যাকআপ হয়েছে';

  @override
  String get backupFailed =>
      'ব্যাকআপ শেষ হয়নি। আপনার ডেটা যেমন ছিল তেমনই আছে; আবার চেষ্টা করুন।';

  @override
  String get autoBackupSection => 'স্বয়ংক্রিয়';

  @override
  String get autoBackup => 'সাপ্তাহিক ব্যাকআপ';

  @override
  String get autoBackupHint =>
      'কানেক্ট থাকলে Google Drive-এ, সাথে এই ফোনেও একটি কপি';

  @override
  String get wifiOnly => 'শুধু Wi-Fi';

  @override
  String get wifiOnlyHint => 'Drive ব্যাকআপে মোবাইল ডেটা ব্যবহার করবেন না';

  @override
  String get driveConnect => 'Google Drive কানেক্ট করুন';

  @override
  String get driveConnectHint => 'খরচা শুধু নিজের তৈরি ব্যাকআপগুলোই দেখতে পারে';

  @override
  String get driveDisconnect => 'ডিসকানেক্ট';

  @override
  String get driveUnavailable =>
      'এই ভার্সনে Google Drive সেট আপ করা নেই। ফাইল ব্যাকআপ সব জায়গায় কাজ করে।';

  @override
  String get driveFailed =>
      'Google Drive-এ পৌঁছানো গেল না। ইন্টারনেট চেক করে আবার চেষ্টা করুন।';

  @override
  String get restoreSection => 'রিস্টোর';

  @override
  String get restoreFromFile => 'ফাইল থেকে রিস্টোর';

  @override
  String get restoreFromDrive => 'Google Drive থেকে রিস্টোর';

  @override
  String get restoreFromDevice => 'এই ফোনে থাকা কপি';

  @override
  String get restoreFromDeviceHint =>
      'প্রতি সপ্তাহে এবং ইমপোর্ট বা রিস্টোরের আগে নিজে থেকেই তৈরি হয়';

  @override
  String get noBackupsFound => 'কোনো ব্যাকআপ পাওয়া যায়নি';

  @override
  String get restoreTitle => 'রিস্টোর';

  @override
  String get restoreMade => 'তৈরি';

  @override
  String get restoreEntries => 'এন্ট্রি';

  @override
  String get restoreDates => 'তারিখ';

  @override
  String get restoreApp => 'অ্যাপ ভার্সন';

  @override
  String get encryptedBackup => 'পাসফ্রেজ দিয়ে সুরক্ষিত';

  @override
  String get restoreMode => 'কীভাবে রিস্টোর করবেন';

  @override
  String get modeReplace => 'বদলে দিন';

  @override
  String get modeReplaceHint => 'এই ফোনের ডেটার জায়গায় ব্যাকআপের ডেটা বসবে।';

  @override
  String get modeMerge => 'মিলিয়ে নিন';

  @override
  String get modeMergeHint =>
      'এই ফোনের ডেটা থাকবে, আর ব্যাকআপে যা নেই তা যোগ হবে। দুটোতেই একই এন্ট্রি থাকলে নতুন এডিটটি থাকবে।';

  @override
  String get restoreReplaceButton => 'আমার ডেটা বদলে দিন';

  @override
  String get restoreMergeButton => 'আমার ডেটার সাথে মেলান';

  @override
  String get safetyCopyNote =>
      'আগে আপনার বর্তমান ডেটার একটি কপি এই ফোনে রাখা হয়।';

  @override
  String get restoring => 'রিস্টোর হচ্ছে…';

  @override
  String get restoreDone => 'রিস্টোর সম্পন্ন';

  @override
  String get restoreVerified =>
      'প্রতিটি ফাইলের চেকসাম মিলেছে এবং ডেটাবেস পরীক্ষায় পাস করেছে।';

  @override
  String restoreSummary(int accounts, int entries, int receipts) {
    return '$accountsটি অ্যাকাউন্ট · $entriesটি এন্ট্রি · $receiptsটি রসিদ';
  }

  @override
  String get failNotBackup => 'এটি খরচার ব্যাকআপ ফাইল নয়।';

  @override
  String get failNewer =>
      'এই ব্যাকআপ খরচার নতুন ভার্সনের। অ্যাপ আপডেট করে আবার চেষ্টা করুন।';

  @override
  String get failPassphrase => 'এই পাসফ্রেজ দিয়ে ব্যাকআপটি খোলে না।';

  @override
  String get failDamaged =>
      'এই ব্যাকআপটি নষ্ট: একটি চেকসাম মিলছে না। আপনার ডেটা যেমন ছিল তেমনই আছে।';

  @override
  String get failIntegrity =>
      'এই ব্যাকআপের ডেটাবেস নষ্ট। আপনার ডেটা যেমন ছিল তেমনই আছে।';

  @override
  String get failConflict =>
      'এই ব্যাকআপ মেলানো গেল না। আপনার ডেটা যেমন ছিল তেমনই আছে; এর বদলে “বদলে দিন” চেষ্টা করুন।';

  @override
  String get importTitle => 'ইমপোর্ট';

  @override
  String get importTile => 'Hysab Kytab থেকে ইমপোর্ট';

  @override
  String get importTileHint => 'খরচার এক্সপোর্ট আর অন্য CSV ফাইলও';

  @override
  String get importIntro =>
      'Hysab Kytab-এ More → Export → Export All খুলুন, তারপর সেই ফাইলটি এখানে বাছুন। খরচার এক্সপোর্ট আর অন্য অ্যাপের CSV ফাইলও চলবে।';

  @override
  String get chooseFile => 'ফাইল বাছুন';

  @override
  String get reading => 'পড়া হচ্ছে…';

  @override
  String get importUnreadable =>
      'ফাইলটি পড়া গেল না। একটি Excel (.xls, .xlsx) বা CSV ফাইল বাছুন।';

  @override
  String get importEmpty => 'এই ফাইলে কোনো এন্ট্রি পাওয়া যায়নি।';

  @override
  String get importBackupFile =>
      'এটি একটি অ্যাপের ব্যাকআপ (.db), যা ইমপোর্ট করা যায় না। Hysab Kytab-এ More → Export → Export All খুলে একটি Excel ফাইল সেভ করুন, তারপর সেই ফাইলটি এখানে বাছুন।';

  @override
  String get importEncrypted =>
      'এই ফাইলটি পাসওয়ার্ড দিয়ে সুরক্ষিত। এটি Excel বা Google Sheets-এ খুলুন, পাসওয়ার্ড ছাড়া একটি কপি সেভ করুন, তারপর সেই কপিটি এখানে বেছে নিন।';

  @override
  String get mapColumns => 'কলাম মিলিয়ে নিন';

  @override
  String get mapColumnsHint =>
      'খরচাকে বলে দিন কোন কলামে কী আছে। ধরনের কলাম না থাকলে মাইনাস পরিমাণগুলো খরচ ধরা হবে।';

  @override
  String get colAmount => 'পরিমাণ';

  @override
  String get colType => 'ধরন';

  @override
  String get notInFile => 'ফাইলে নেই';

  @override
  String get dateOrder => 'তারিখের ক্রম';

  @override
  String get defaultAccount => 'অ্যাকাউন্ট ছাড়া সারির জন্য অ্যাকাউন্ট';

  @override
  String get continueLabel => 'এগিয়ে যান';

  @override
  String get importReady => 'ইমপোর্টের জন্য তৈরি';

  @override
  String importNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি নতুন এন্ট্রি',
      one: '1টি নতুন এন্ট্রি',
      zero: 'নতুন কোনো এন্ট্রি নেই',
    );
    return '$_temp0';
  }

  @override
  String importAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি আগেই ইমপোর্ট হয়েছে',
      one: '1টি আগেই ইমপোর্ট হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি সারি একবার দেখে নিন',
      one: '1টি সারি একবার দেখে নিন',
    );
    return '$_temp0';
  }

  @override
  String warnUnreadable(int row) {
    return 'সারি $row: তারিখ বা পরিমাণ পড়া যায়নি, তাই বাদ দেওয়া হয়েছে';
  }

  @override
  String warnUnpaired(int row, String account) {
    return 'সারি $row: মিলানো সারি ছাড়া একটি ট্রান্সফার, $account-এ সমন্বয় হিসেবে রাখা হয়েছে';
  }

  @override
  String warnZeroAmount(int row) {
    return 'সারি $row: পরিমাণ 0, তাই বাদ দেওয়া হয়েছে';
  }

  @override
  String warnNoAccount(int row, String account) {
    return 'সারি $row: অ্যাকাউন্টের নাম নেই, তাই $account-এ রাখা হয়েছে';
  }

  @override
  String warnNoDate(int row, String tag) {
    return 'সারি $row: ফাইলে তারিখ নেই, তাই উপরের সারির দিনে রাখা হয়েছে, ট্যাগ $tag';
  }

  @override
  String get tagDateMissing => 'তারিখ নেই';

  @override
  String get namesTitle => 'অ্যাকাউন্ট আর ব্যক্তি';

  @override
  String get namesHint =>
      'Hysab Kytab ব্যক্তিদেরও অ্যাকাউন্ট হিসেবে রাখে। কে ব্যক্তি তা চিহ্নিত করুন, তাদের ট্রান্সফারগুলো ধার হয়ে যাবে।';

  @override
  String get roleAccount => 'অ্যাকাউন্ট';

  @override
  String get rolePerson => 'ব্যক্তি';

  @override
  String get nameExisting => 'খরচায় আগে থেকেই আছে';

  @override
  String nameEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি',
      one: '1টি এন্ট্রি',
      zero: 'শুধু শুরুর ব্যালেন্স',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'ইমপোর্ট করুন';

  @override
  String get importing => 'ইমপোর্ট হচ্ছে…';

  @override
  String get importDone => 'ইমপোর্ট সম্পন্ন';

  @override
  String get reportImported => 'ইমপোর্ট হয়েছে';

  @override
  String get reportDuplicates => 'আগে থেকেই ছিল';

  @override
  String get reportSkipped => 'ইমপোর্ট হয়নি';

  @override
  String get reportAccounts => 'নতুন অ্যাকাউন্ট';

  @override
  String get reportPeople => 'নতুন ব্যক্তি';

  @override
  String get reportCategories => 'নতুন ক্যাটাগরি';

  @override
  String skipBetweenPeople(int row) {
    return 'সারি $row: দুজন ব্যক্তির মধ্যে ট্রান্সফার ইমপোর্ট হয় না';
  }

  @override
  String skipPersonAdjustment(int row) {
    return 'সারি $row: কোনো ব্যক্তির ওপর মিলানো সারি ছাড়া ট্রান্সফার ইমপোর্ট হয় না';
  }

  @override
  String skipSameAccount(int row) {
    return 'সারি $row: একই অ্যাকাউন্ট থেকে সেই অ্যাকাউন্টেই ট্রান্সফার ইমপোর্ট হয় না';
  }

  @override
  String get importNothingNew => 'এই ফাইলের সবকিছু আগে থেকেই খরচায় আছে।';

  @override
  String get importFailed =>
      'ইমপোর্ট শেষ হয়নি। কিছুই বদলায়নি; আবার চেষ্টা করুন।';

  @override
  String get backupNudgeTitle => 'আপনার ডেটার ব্যাকআপ নিন';

  @override
  String get backupNudgeNever => 'আপনি এখনো কোনো ব্যাকআপ নেননি।';

  @override
  String backupNudgeDays(int days) {
    return 'শেষ ব্যাকআপ $days দিন আগে।';
  }

  @override
  String get integrityTitle => 'আপনার ডেটায় নজর দেওয়া দরকার';

  @override
  String get integrityBody =>
      'নিরাপত্তা পরীক্ষায় সমস্যা পাওয়া গেছে। সাবধানতার জন্য একটি ব্যাকআপ থেকে রিস্টোর করুন।';

  @override
  String get monthStartLastWorking => 'শেষ কর্মদিবস';

  @override
  String get haptics => 'হালকা ভাইব্রেশন';

  @override
  String get hapticsHint => 'বাছাই, সেভ বা ডিলিট করলে হালকা কম্পন';

  @override
  String get appLock => 'অ্যাপ লক';

  @override
  String get appLockHint => 'খরচা খুলতে পিন, ফিঙ্গারপ্রিন্ট বা ফেস';

  @override
  String get on => 'চালু';

  @override
  String get off => 'বন্ধ';

  @override
  String get turnOnLock => 'অ্যাপ লক চালু করুন';

  @override
  String get choosePin => '4 সংখ্যার একটি পিন বাছুন';

  @override
  String get confirmPin => 'আবার লিখুন';

  @override
  String get pinMismatch => 'দুটো মিলল না। আবার চেষ্টা করুন।';

  @override
  String get enterPin => 'আপনার পিন লিখুন';

  @override
  String get currentPin => 'আপনার বর্তমান পিন লিখুন';

  @override
  String get wrongPin => 'ভুল পিন';

  @override
  String pinPaused(String time) {
    return 'অনেকবার চেষ্টা হয়েছে। $time পরে আবার চেষ্টা করুন।';
  }

  @override
  String get forgotPin => 'পিন ভুলে গেছেন?';

  @override
  String get forgotPinReason => 'খরচার লক বন্ধ করতে নিশ্চিত করুন যে এটা আপনি';

  @override
  String get lockTurnedOff =>
      'অ্যাপ লক বন্ধ। আরও → অ্যাপ লক-এ গিয়ে নতুন পিন দিতে পারেন।';

  @override
  String get unlockReason => 'খরচা আনলক করুন';

  @override
  String get useBiometrics => 'ফিঙ্গারপ্রিন্ট বা ফেস';

  @override
  String get useBiometricsHint => 'পিন না লিখেই খুলুন';

  @override
  String get changePin => 'পিন বদলান';

  @override
  String get turnOffLock => 'অ্যাপ লক বন্ধ করুন';

  @override
  String get lockAfter => 'কখন লক হবে';

  @override
  String get lockAfterHint => 'খরচা কতক্ষণ ব্যাকগ্রাউন্ডে থাকতে পারবে';

  @override
  String get lockImmediately => 'সাথে সাথে';

  @override
  String lockSeconds(int n) {
    return '$n সেকেন্ড';
  }

  @override
  String lockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n মিনিট',
      one: '1 মিনিট',
    );
    return '$_temp0';
  }

  @override
  String get lockIsOn => 'অ্যাপ লক চালু আছে';

  @override
  String get pinChanged => 'পিন বদলানো হয়েছে';

  @override
  String get welcomeTitle => 'জানুন আপনার টাকা কোথায় যায়';

  @override
  String get welcomeBody =>
      'কয়েক সেকেন্ডে খরচ লিখুন। মোট হিসাব, বাজেট আর রিপোর্ট খরচা নিজেই রাখবে।';

  @override
  String get promiseOffline => 'অফলাইনে চলে। কখনো সাইন-আপ লাগে না।';

  @override
  String get promiseBackup =>
      'ব্যাকআপ আপনার ফোনে বা আপনার নিজের Google Drive-এ';

  @override
  String get promisePayday => 'বেতনের তারিখ মেনে চলা বাজেট';

  @override
  String get promiseFree => 'ফ্রি, আর কখনো কোনো বিজ্ঞাপন নেই';

  @override
  String get setupTitle => 'নিজের মতো সাজিয়ে নিন';

  @override
  String get setupBody => 'এগুলো পরে যেকোনো সময় আরও-তে গিয়ে বদলাতে পারবেন।';

  @override
  String get country => 'দেশ';

  @override
  String get countryHint =>
      'অ্যাকাউন্ট যোগ করার সময় আপনার দেশের ব্যাংক আর ওয়ালেট দেখায়';

  @override
  String get countryOther => 'অন্যান্য / আন্তর্জাতিক';

  @override
  String get banksIn => 'ব্যাংক আর ওয়ালেট:';

  @override
  String get mostUsedFirst => 'বেশি ব্যবহৃতগুলো আগে';

  @override
  String get mostUsedFirstOn =>
      'যে অ্যাকাউন্ট বেশি ব্যবহার করেন সেগুলো আগে, হোমেও';

  @override
  String get categoriesMostUsedOn =>
      'এন্ট্রি যোগ করার সময় সবচেয়ে বেশি ব্যবহৃত ক্যাটাগরি আগে';

  @override
  String get mostUsedFirstOff => 'আপনার নিজের ক্রম: হ্যান্ডেল টেনে সাজান';

  @override
  String get yourOrder => 'নিজের ক্রম';

  @override
  String get toPay => 'দিতে হবে';

  @override
  String get toPayEmptyTitle => 'দেওয়ার কিছু নেই';

  @override
  String get toPayEmptyBody =>
      'যা এখনো দিতে বাকি, যেমন দান, কোনো বিল বা কথা দেওয়া টাকা, এখানে লিখে রাখুন যাতে ভুলে না যান।';

  @override
  String get toPayAllDone => 'সব দেওয়া হয়েছে। তালিকায় আর কিছু নেই।';

  @override
  String get addToPay => 'দেওয়ার কিছু যোগ করুন';

  @override
  String get editToPay => 'দিতে হবে';

  @override
  String get toPayWhat => 'কীসের জন্য';

  @override
  String get toPayWhatHint => 'দান, স্কুলের বেতন, আলীর জন্য উপহার…';

  @override
  String get toPayWhatRequired => 'কীসের জন্য তা লিখুন';

  @override
  String get amountLabel => 'পরিমাণ';

  @override
  String get noDueDate => 'কোনো তারিখ নেই';

  @override
  String get dueToday => 'আজ দিতে হবে';

  @override
  String dueOn(String date) {
    return '$date তারিখে দিতে হবে';
  }

  @override
  String overdueSince(String date) {
    return '$date থেকে বাকি';
  }

  @override
  String get categoryLater => 'ক্যাটাগরি (ঐচ্ছিক)';

  @override
  String get stillToPay => 'এখনো দিতে হবে';

  @override
  String get pay => 'পরিশোধ করুন';

  @override
  String get paid => 'পরিশোধিত';

  @override
  String paidOn(String date) {
    return '$date তারিখে পরিশোধিত';
  }

  @override
  String get markPaidNoEntry => 'এন্ট্রি ছাড়াই পরিশোধিত চিহ্নিত করুন';

  @override
  String get toPayMarkedPaid => 'পরিশোধিত চিহ্নিত হয়েছে';

  @override
  String get markNotPaid => 'আবার তালিকায়';

  @override
  String get markNotPaidHint =>
      'এর এন্ট্রি থেকে যাবে; দরকার হলে আলাদা করে ডিলিট করুন';

  @override
  String get deleteToPayTitle => 'এটি ডিলিট করবেন?';

  @override
  String get deleteToPayBody =>
      'এটি আপনার দেওয়ার তালিকা থেকে সরে যাবে। এর জন্য আগে লেখা কোনো এন্ট্রি থেকে যাবে।';

  @override
  String get homeCurrency => 'মুদ্রা';

  @override
  String get homeCurrencyHint => 'মোট হিসাব আর নতুন অ্যাকাউন্টের জন্য';

  @override
  String get extrasTitle => 'আরও দুটো জিনিস';

  @override
  String get extrasBody => 'দুটোই ঐচ্ছিক।';

  @override
  String get extrasImport => 'Hysab Kytab থেকে আসছেন?';

  @override
  String get extrasImportHint => 'আপনার পুরোনো হিসাব একবারে নিয়ে আসুন';

  @override
  String get extrasLock => 'খরচা পিন দিয়ে লক করুন';

  @override
  String get extrasLockHint => 'অথবা ফিঙ্গারপ্রিন্ট বা ফেস দিয়ে';

  @override
  String get howToUse => 'খরচা কীভাবে ব্যবহার করবেন';

  @override
  String tourProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String get tourAddTitle => 'এন্ট্রি যোগ করুন';

  @override
  String get tourAddBody =>
      '+ চেপে লিখুন খরচ বা আয়, নিজের অ্যাকাউন্টগুলোর মধ্যে ট্রান্সফার, অথবা দেওয়া বা ফেরত পাওয়া ধার।';

  @override
  String get tourSummaryTitle => 'এক নজরে আপনার মাস';

  @override
  String get tourSummaryBody =>
      'আপনার কাছে কত আছে, আর এ মাসে কত এল আর গেল। বিস্তারিত দেখতে কোনো অঙ্কে ট্যাপ করুন।';

  @override
  String get tourEyeTitle => 'টাকার অঙ্ক লুকান বা দেখান';

  @override
  String get tourEyeBody =>
      'আশেপাশের লোকজনের কাছ থেকে ব্যালেন্স লুকাতে চোখের আইকনে ট্যাপ করুন। সবসময় লুকানো অবস্থায় খুলতে আরও-তে “ব্যালেন্স লুকান” চালু করুন।';

  @override
  String get tourAccountsTitle => 'আপনার অ্যাকাউন্ট';

  @override
  String get tourAccountsBody =>
      'ক্যাশ, ব্যাংক আর ওয়ালেট, তাদের ব্যালেন্সসহ। নতুন যোগ করতে বা বদলাতে “অ্যাকাউন্ট”-এ ট্যাপ করুন।';

  @override
  String get tourTransactionsBody =>
      'একবারে এক মাস, নতুনগুলো আগে। তীর চিহ্নে অন্য মাসে যান; চিপ দিয়ে ছেঁকে নিন বা খুঁজুন। এডিট করতে এন্ট্রি ডানে সোয়াইপ করুন, ডিলিট করতে বাঁয়ে।';

  @override
  String get tourReportsBody =>
      'আপনার টাকা কোথায় যায় তার চার্ট, যেকোনো মাস, বছর বা নিজের বাছা তারিখের জন্য।';

  @override
  String get tourMoreBody =>
      'বাজেট, লোকজন (ধার), ব্যাকআপ আর সেটিংস। এই পরিচিতি এখান থেকে যেকোনো সময় আবার দেখতে পারবেন।';

  @override
  String get skip => 'বাদ দিন';

  @override
  String get next => 'পরের';

  @override
  String get startUsing => 'খরচা শুরু করুন';

  @override
  String get categories => 'ক্যাটাগরি';

  @override
  String get addCategory => 'ক্যাটাগরি যোগ করুন';

  @override
  String get editCategory => 'ক্যাটাগরি এডিট করুন';

  @override
  String get categoryName => 'নাম';

  @override
  String get categoryIcon => 'আইকন';

  @override
  String get categoryArchived => 'ক্যাটাগরি আর্কাইভ হয়েছে';

  @override
  String duplicateCategoryName(String name) {
    return '$name নামে আপনার একটি ক্যাটাগরি আগেই আছে';
  }

  @override
  String get noCategories => 'এখানে এখনো কোনো ক্যাটাগরি নেই';

  @override
  String get about => 'অ্যাপ সম্পর্কে';

  @override
  String version(String version) {
    return 'ভার্সন $version';
  }

  @override
  String get noAds =>
      'কখনো বিজ্ঞাপন নেই। আপনি নিজে ব্যাকআপ না নিলে আপনার ডেটা আপনার ফোনেই থাকে।';

  @override
  String get logosNotice =>
      'ব্যাংক ও ওয়ালেটের লোগো তাদের মালিকদের এবং শুধু আপনার অ্যাকাউন্ট সহজে খুঁজে পেতে দেখানো হয়। খরচা এদের কারও সঙ্গে যুক্ত নয়। আপনি এদের কারও প্রতিনিধি হলে এবং লোগো সরাতে চাইলে আমাদের সঙ্গে যোগাযোগ করুন, আমরা সরিয়ে দেব।';

  @override
  String get whatsNew => 'নতুন কী আছে';

  @override
  String get contactUs => 'যোগাযোগ করুন';

  @override
  String get contactUsHint =>
      'আমাদের ইমেইল করুন, সাথে ছোট একটি টেকনিক্যাল রিপোর্ট';

  @override
  String get copyDiagnostics => 'টেকনিক্যাল তথ্য কপি করুন';

  @override
  String get diagnosticsCopied => 'তথ্য কপি হয়েছে। আপনার মেসেজে পেস্ট করুন।';

  @override
  String get supportSubject => 'খরচা সাপোর্ট';

  @override
  String get hideBalancesHint => 'সবসময় মোট আর ব্যালেন্স লুকিয়ে অ্যাপ খুলুন';

  @override
  String get copyDiagnosticsHint =>
      'আমাদের মেসেজে পেস্ট করার জন্য ছোট একটি টেকনিক্যাল রিপোর্ট';

  @override
  String get noAccounts =>
      'এখনো কোনো অ্যাকাউন্ট নেই। লেখা শুরু করতে একটি যোগ করুন।';

  @override
  String get bioFaceId => 'Face ID';

  @override
  String get bioTouchId => 'Touch ID';

  @override
  String get bioFace => 'ফেস আনলক';

  @override
  String get bioFingerprint => 'ফিঙ্গারপ্রিন্ট';

  @override
  String offerBiometricTitle(String name) {
    return '$name দিয়ে আনলক করবেন?';
  }

  @override
  String get offerBiometricBody =>
      'পিন লেখার চেয়ে দ্রুত। আপনার পিনও কাজ করবে।';

  @override
  String useBiometricNamed(String name) {
    return '$name ব্যবহার করুন';
  }

  @override
  String get notNow => 'এখন না';

  @override
  String enableBiometricReason(String name) {
    return 'খরচার জন্য $name চালু করতে নিশ্চিত করুন';
  }

  @override
  String get privacyPolicy => 'প্রাইভেসি পলিসি';

  @override
  String get privacyPolicyHint => 'খরচা কী সংরক্ষণ করে, আর কোথায়';

  @override
  String get showBalancesReason => 'আপনার ব্যালেন্স দেখান';

  @override
  String get deleteEntryTitle => 'এই এন্ট্রি ডিলিট করবেন?';

  @override
  String get deleteEntryBody =>
      'এটি আপনার ব্যালেন্স আর রিপোর্ট থেকে সরে যাবে। সাথে সাথে ফিরিয়ে আনতে পারবেন।';

  @override
  String get searchPeople => 'লোকজন খুঁজুন';

  @override
  String get sortLargest => 'বড় অঙ্ক আগে';

  @override
  String get sortSmallest => 'ছোট অঙ্ক আগে';

  @override
  String get sortName => 'নাম অনুযায়ী';

  @override
  String get sortBy => 'সাজান';

  @override
  String get nobodyOwesYou => 'এখন কারো কাছে আপনার কোনো পাওনা নেই।';

  @override
  String get youOweNobody => 'এখন কারো কাছে আপনার কোনো দেনা নেই।';

  @override
  String get noneSettled => 'এখনো কারো সাথে হিসাব মেটেনি।';

  @override
  String noPeopleMatch(String query) {
    return '“$query” নামে কাউকে পাওয়া যায়নি';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন',
      one: '1 জন',
    );
    return '$_temp0';
  }

  @override
  String get split => 'ভাগ';

  @override
  String get splitWith => 'কার সাথে ভাগ';

  @override
  String splitTitle(String amount) {
    return '$amount ভাগ করুন';
  }

  @override
  String get splitHint =>
      'আপনার ভাগ খরচ হিসেবে সেভ হবে। প্রত্যেকের ভাগ আপনার দেওয়া ধার হিসেবে সেভ হবে।';

  @override
  String get splitYou => 'আপনি';

  @override
  String get splitEqually => 'সমান ভাগ করুন';

  @override
  String splitLeft(String amount) {
    return 'আরও $amount ভাগ করা বাকি';
  }

  @override
  String splitOver(String amount) {
    return 'বিলের চেয়ে $amount বেশি';
  }

  @override
  String splitAddsUp(String amount) {
    return 'মোট $amount';
  }

  @override
  String get saveSplit => 'ভাগ সেভ করুন';

  @override
  String settleAmount(String amount) {
    return '$amount মেটান';
  }

  @override
  String get theyPaidBack => 'তিনি ফেরত দিয়েছেন';

  @override
  String get theyPaidBackHint =>
      'যে টাকা পেয়েছেন তা আপনার কোনো অ্যাকাউন্টে লিখুন';

  @override
  String get iPaidBack => 'আমি ফেরত দিয়েছি';

  @override
  String get iPaidBackHint =>
      'যে টাকা দিয়েছেন তা আপনার কোনো অ্যাকাউন্ট থেকে লিখুন';

  @override
  String get writeItOff => 'মাফ করে দিন';

  @override
  String get writeItOffHint =>
      'এই টাকা আর ফেরত আসবে না। কোনো অ্যাকাউন্ট বদলাবে না।';

  @override
  String get theyLetItGo => 'তিনি মাফ করেছেন';

  @override
  String get theyLetItGoHint =>
      'এটা আর আপনাকে দিতে হবে না। কোনো অ্যাকাউন্ট বদলাবে না।';

  @override
  String get writeOff => 'মাফ করুন';

  @override
  String writeOffBody(String name) {
    return '$name এই টাকা ফেরত দেবেন না।';
  }

  @override
  String forgiveBody(String name) {
    return '$name এই টাকা মাফ করে দিয়েছেন। এটা আর আপনাকে দিতে হবে না।';
  }

  @override
  String get writeOffWhole => 'পুরো বাকি। আংশিকের জন্য কমিয়ে দিন।';

  @override
  String writeOffTooMuch(String amount) {
    return 'সর্বোচ্চ $amount';
  }

  @override
  String writeOffNoAccounts(String name) {
    return 'আপনার অ্যাকাউন্ট যেমন আছে তেমনই থাকবে। এতে শুধু $name-এর কাছে আপনার পাওনা বন্ধ হবে, আর এটা খরচ হিসেবে ধরা হবে না।';
  }

  @override
  String get forgiveNoAccounts =>
      'আপনার অ্যাকাউন্ট যেমন আছে তেমনই থাকবে। এটা আয় হিসেবে ধরা হবে না।';

  @override
  String writeOffAction(String amount) {
    return '$amount মাফ করুন';
  }

  @override
  String forgiveAction(String amount) {
    return '$amount মাফ হিসেবে লিখুন';
  }

  @override
  String get writtenOff => 'মাফ করা';

  @override
  String get forgiven => 'মাফ পাওয়া';

  @override
  String get writeOffDeleted => 'মাফের এন্ট্রি ডিলিট হয়েছে';

  @override
  String get forgivenToYou => 'আপনাকে মাফ করা হয়েছে';

  @override
  String get updateTitle => 'খরচা আপডেট করার সময় হয়েছে';

  @override
  String get updateBody =>
      'এই ভার্সন আর চলবে না। খরচা ব্যবহার করতে থাকতে আপডেট করুন; আপনার লেখা সবকিছু আপনার ফোনেই থাকবে।';

  @override
  String get updateNow => 'আপডেট করুন';

  @override
  String get shareApp => 'খরচা শেয়ার করুন';

  @override
  String get shareAppHint => 'বন্ধুকে জানান';

  @override
  String shareAppText(String link) {
    return 'আমি আমার খরচের হিসাব খরচা অ্যাপে রাখি। এটা ফ্রি, ইন্টারনেট ছাড়াই চলে আর কোনো বিজ্ঞাপন নেই: $link';
  }

  @override
  String get rateApp => 'খরচাকে রেটিং দিন';

  @override
  String get rateAppHint => 'Google Play-তে';

  @override
  String get moreApps => 'আমাদের আরও অ্যাপ';

  @override
  String get ratingTitle => 'Google Play-তে খরচাকে রেটিং দেবেন?';

  @override
  String get ratingBody =>
      'আপনার রেটিং অন্যদের এটা খুঁজে পেতে সাহায্য করে। মাত্র কয়েক সেকেন্ড লাগবে।';

  @override
  String get ratingRate => 'রেটিং দিন';

  @override
  String get ratingLater => 'এখন না';

  @override
  String get chooseMonth => 'মাস বাছুন';

  @override
  String get moneyIn => 'আয়';

  @override
  String get moneyOut => 'ব্যয়';

  @override
  String get accountBalance => 'ব্যালেন্স';

  @override
  String get moneyInThisMonth => 'এ মাসে এসেছে';

  @override
  String budgetOf(String amount) {
    return 'বাজেট $amount';
  }

  @override
  String get noBudgetYet => 'এ মাসে কোনো বাজেট নেই';

  @override
  String get noOverallBudget => 'সামগ্রিক বাজেট নেই';

  @override
  String leftThisMonth(String amount) {
    return 'এ মাসে $amount বাকি';
  }

  @override
  String overThisMonth(String amount) {
    return 'এ মাসে $amount বেশি';
  }

  @override
  String openedAt(String amount) {
    return 'মাসের শুরু $amount';
  }

  @override
  String get backToThisMonth => 'এই মাসে ফিরুন';

  @override
  String toPayDue(String title, String date) {
    return '$title, $date তারিখে দিতে হবে';
  }

  @override
  String toPayWasDue(String title, String date) {
    return '$title, $date তারিখে দেওয়ার কথা ছিল';
  }

  @override
  String moreToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+আরও $countটি',
      one: '+আরও 1টি',
    );
    return '$_temp0';
  }

  @override
  String toPayTotal(String amount) {
    return '$amount দিতে হবে';
  }

  @override
  String get sortNewest => 'নতুনগুলো আগে';

  @override
  String get sortOldest => 'পুরোনোগুলো আগে';

  @override
  String get sortShortNewest => 'নতুন';

  @override
  String get sortShortOldest => 'পুরোনো';

  @override
  String get sortShortLargest => 'বড় অঙ্ক';

  @override
  String get sortShortSmallest => 'ছোট অঙ্ক';

  @override
  String get splitCategories => 'ক্যাটাগরিতে ভাগ';

  @override
  String get addCategoryLine => 'ক্যাটাগরি যোগ করুন';

  @override
  String leftToAssign(String amount) {
    return 'আরও $amount বাকি';
  }

  @override
  String overTotal(String amount) {
    return 'মোটের চেয়ে $amount বেশি';
  }

  @override
  String get problemSplit => 'ভাগগুলোর যোগফল মোটের সমান হতে হবে';

  @override
  String get toPersonLink => 'এটা অ্যাকাউন্ট নয়, একজন ব্যক্তি';

  @override
  String get toAccountLink => 'এটা ব্যক্তি নয়, একটি অ্যাকাউন্ট';

  @override
  String moveToPeople(String name) {
    return '$name-কে লোকজনে সরান';
  }

  @override
  String moveToAccounts(String name) {
    return '$name-কে অ্যাকাউন্টে সরান';
  }

  @override
  String moveToPeopleIntro(String name) {
    return '$name অ্যাকাউন্ট থেকে সরে লোকজনে যোগ হবে। এর এন্ট্রিগুলো ধার হয়ে যাবে:';
  }

  @override
  String moveToPeopleJoins(String name) {
    return '$name অ্যাকাউন্ট থেকে সরে লোকজনে আগে থেকে থাকা $name-এর সাথে মিশে যাবে। এর এন্ট্রিগুলো ধার হয়ে যাবে:';
  }

  @override
  String moveToAccountsIntro(String name) {
    return '$name লোকজন থেকে সরে একটি অ্যাকাউন্ট হবে। তাদের ধারগুলো ট্রান্সফার হয়ে যাবে:';
  }

  @override
  String convertTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ট্রান্সফার',
      one: '1টি ট্রান্সফার',
    );
    return '$_temp0';
  }

  @override
  String convertLoansWith(String name) {
    return '$name-এর সাথে ধার';
  }

  @override
  String get convertStarting => 'শুরুর ব্যালেন্স';

  @override
  String convertStartingOf(String name) {
    return '$name-এর শুরুর ব্যালেন্স';
  }

  @override
  String get convertStartingAccount => 'অ্যাকাউন্টের শুরুর ব্যালেন্স';

  @override
  String convertPaidByCount(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name-এর দেওয়া $countটি',
      one: '$name-এর দেওয়া 1টি',
    );
    return '$_temp0';
  }

  @override
  String get convertBorrowedSpent => 'ধার নিয়ে খরচ করা';

  @override
  String convertCorrectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি সংশোধন',
      one: '1টি সংশোধন',
    );
    return '$_temp0';
  }

  @override
  String get convertWriteOffs => 'মাফ করা টাকা';

  @override
  String convertLoansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ধার',
      one: '1টি ধার',
    );
    return '$_temp0';
  }

  @override
  String convertTransfersWith(String name) {
    return '$name-এর সাথে ট্রান্সফার';
  }

  @override
  String convertWriteOffsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি মাফ',
      one: '1টি মাফ',
    );
    return '$_temp0';
  }

  @override
  String get convertCorrections => 'ব্যালেন্স সংশোধন';

  @override
  String convertThroughTitle(String name) {
    return '$name আপনার হয়ে যা দিয়েছেন, তা কোন অ্যাকাউন্টের মাধ্যমে লিখবেন:';
  }

  @override
  String convertThroughHint(String account) {
    return '$account-এর ব্যালেন্স বদলাবে না: প্রতিটি টাকা আগে ধার হিসেবে আসে, তারপর খরচ হয়।';
  }

  @override
  String get convertAccountType => 'অ্যাকাউন্টের ধরন';

  @override
  String get convertAfter => 'পরে';

  @override
  String personOwesYou(String name, String amount) {
    return '$name আপনাকে $amount দেবেন';
  }

  @override
  String youOwePerson(String name, String amount) {
    return 'আপনি $name-কে $amount দেবেন';
  }

  @override
  String personSettled(String name) {
    return '$name-এর সাথে হিসাব মিটেছে';
  }

  @override
  String get convertBackupNote =>
      'আগে এই ফোনে একটি ব্যাকআপ সেভ হবে। আগের অবস্থায় ফিরতে সেটি রিস্টোর করুন।';

  @override
  String convertBlockedRepeating(String name) {
    return 'রিপিট হওয়া এন্ট্রিগুলো $name ব্যবহার করে। আগে সেগুলো বদলান বা বন্ধ করুন: আরও → নিয়মিত।';
  }

  @override
  String convertBlockedCurrencies(String name) {
    return '$name-এর টাকা একাধিক মুদ্রায় আছে, তাই এটা করা যাবে না।';
  }

  @override
  String convertBlockedNoThrough(String currency, String name) {
    return '$name-এর দেওয়া টাকা লেখার জন্য অন্য কোনো $currency অ্যাকাউন্ট নেই। আগে একটি যোগ করুন।';
  }

  @override
  String convertBlockedName(String name) {
    return '$name নামে একটি অ্যাকাউন্ট আগেই আছে। আগে যেকোনো একটির নাম বদলান।';
  }

  @override
  String convertDonePerson(String name) {
    return '$name এখন লোকজনে আছে';
  }

  @override
  String convertDoneAccount(String name) {
    return '$name এখন একটি অ্যাকাউন্ট';
  }

  @override
  String get convertFailed => 'সরানো গেল না। কিছুই বদলায়নি।';

  @override
  String get betweenPeople => 'ব্যক্তিদের মধ্যে';

  @override
  String get transferChoose => 'অ্যাকাউন্ট বা ব্যক্তি';

  @override
  String transferOwesYou(String amount) {
    return 'আপনি $amount পাবেন';
  }

  @override
  String transferYouOwe(String amount) {
    return 'আপনি $amount দেবেন';
  }

  @override
  String transferLoanReceived(String person, String amount, String account) {
    return 'ধার হিসেবে সেভ: $person আপনাকে $amount $account-এ দিয়েছেন';
  }

  @override
  String transferLoanGiven(String person, String amount, String account) {
    return 'ধার হিসেবে সেভ: আপনি $person-কে $amount $account থেকে দিয়েছেন';
  }

  @override
  String get swap => 'অদলবদল';

  @override
  String get recordedThrough => 'কোন অ্যাকাউন্টে লেখা';

  @override
  String throughUnchanged(String account) {
    return '$account-এর মাধ্যমে লেখা; এর ব্যালেন্স বদলায় না।';
  }

  @override
  String paidForYou(String from, String to) {
    return '$from আপনার হয়ে $to-কে দিয়েছেন';
  }

  @override
  String paidForYouAmount(String from, String to, String amount) {
    return '$from আপনার হয়ে $to-কে $amount দিয়েছেন';
  }

  @override
  String owesYouAmount(String amount) {
    return 'আপনি $amount পাবেন';
  }

  @override
  String youOweAmount(String amount) {
    return 'আপনি $amount দেবেন';
  }

  @override
  String get problemSamePerson => 'দুজন আলাদা ব্যক্তি বাছুন';

  @override
  String paidForMe(String name) {
    return 'আমার হয়ে $name-কে দিয়েছেন';
  }

  @override
  String paidByForMe(String name) {
    return '$name আমার হয়ে দিয়েছেন';
  }

  @override
  String deletePeopleTransferBody(String from, String to) {
    return 'দুই দিকই ডিলিট হবে: $from থেকে $to-কে দেওয়া।';
  }

  @override
  String splitPart(int index, int count) {
    return '$index/$count';
  }

  @override
  String splitAcross(int count) {
    return '$countটি ক্যাটাগরিতে ভাগ করা';
  }

  @override
  String get deleteSplitTitle => 'পুরো ভাগটি ডিলিট করবেন?';

  @override
  String deleteSplitBody(int count) {
    return 'এই এন্ট্রির সব $countটি অংশ ডিলিট হবে। আপনি ফিরিয়ে আনতে পারবেন।';
  }

  @override
  String get splitIncomplete => 'প্রতিটি লাইনে ক্যাটাগরি আর পরিমাণ দিতে হবে';

  @override
  String get updateAvailableTitle => 'নতুন ভার্সন তৈরি';

  @override
  String get updateAvailableBody =>
      'নতুন সংশোধন আর ফিচারের জন্য খরচা আপডেট করুন। আপনি অ্যাপ ব্যবহার করতে থাকুন, এর মধ্যেই ডাউনলোড হয়ে যাবে।';

  @override
  String get updateDownloaded => 'আপডেট ডাউনলোড হয়েছে';

  @override
  String get restart => 'রিস্টার্ট';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get languageBengali => 'বাংলা';

  @override
  String get shareReport => 'রিপোর্ট শেয়ার করুন';

  @override
  String shareReportHint(String name) {
    return '$name-এর সাথে আপনার সব হিসাবের PDF স্টেটমেন্ট';
  }

  @override
  String get reportPeriod => 'সময়কাল';

  @override
  String get reportThisWeek => 'এই সপ্তাহ';

  @override
  String get reportThisMonth => 'এই মাস';

  @override
  String get reportLastMonth => 'গত মাস';

  @override
  String get reportLast3Months => 'গত 3 মাস';

  @override
  String get reportThisYear => 'এই বছর';

  @override
  String get reportFrom => 'থেকে';

  @override
  String get reportTo => 'পর্যন্ত';

  @override
  String get reportYourName => 'রিপোর্টে আপনার নাম (ঐচ্ছিক)';

  @override
  String reportEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি',
      one: '1টি এন্ট্রি',
      zero: 'কোনো এন্ট্রি নেই',
    );
    return '$_temp0';
  }

  @override
  String get sharePdf => 'PDF শেয়ার করুন';

  @override
  String get pdfStatement => 'হিসাবের স্টেটমেন্ট';

  @override
  String pdfMadeOn(String date) {
    return '$date তারিখে তৈরি';
  }

  @override
  String pdfBetween(String me, String name) {
    return '$me এবং $name-এর মধ্যে';
  }

  @override
  String get pdfBroughtForward => 'আগের জের';

  @override
  String pdfGivenTo(String name) {
    return '$name-কে দেওয়া';
  }

  @override
  String pdfReceivedFrom(String name) {
    return '$name-এর কাছ থেকে পাওয়া';
  }

  @override
  String get pdfDetails => 'বিবরণ';

  @override
  String get pdfGiven => 'দেওয়া';

  @override
  String get pdfReceived => 'পাওয়া';

  @override
  String get pdfBalance => 'বাকি';

  @override
  String pdfOwesYou(String name) {
    return '$name আপনাকে দেবেন';
  }

  @override
  String pdfOwesMe(String name, String me) {
    return '$name $me-কে দেবেন';
  }

  @override
  String pdfYouOwe(String name) {
    return 'আপনি $name-কে দেবেন';
  }

  @override
  String pdfMeOwes(String me, String name) {
    return '$me $name-কে দেবেন';
  }

  @override
  String get pdfMadeWith => 'খরচা অ্যাপ দিয়ে তৈরি';

  @override
  String get pdfPitch =>
      'খরচ আর ধারের হিসাব রাখার ফ্রি অ্যাপ। Google Play থেকে নিন।';

  @override
  String get pdfScan => 'খরচা পেতে স্ক্যান করুন';

  @override
  String pdfPage(int page, int total) {
    return 'পৃষ্ঠা $page/$total';
  }

  @override
  String shareAccountHint(String name) {
    return '$name-এর হিসাবের PDF স্টেটমেন্ট';
  }

  @override
  String get pdfAccountStatement => 'অ্যাকাউন্ট স্টেটমেন্ট';

  @override
  String get pdfMoneyIn => 'জমা';

  @override
  String get pdfMoneyOut => 'খরচ';

  @override
  String get closingBalance => 'শেষ ব্যালেন্স';

  @override
  String reportBalance(String amount) {
    return 'ব্যালেন্স $amount';
  }

  @override
  String get sendFeedback => 'মতামত পাঠান';

  @override
  String get sendFeedbackHint => 'পরামর্শ, সমস্যা, অনুরোধ';

  @override
  String get feedbackIntro =>
      'পরামর্শ, সমস্যা, যেকোনো কিছু। আমরা প্রতিটি বার্তা পড়ি।';

  @override
  String get feedbackIdea => 'পরামর্শ';

  @override
  String get feedbackProblem => 'সমস্যা';

  @override
  String get feedbackMessageHint => 'কী থাকলে খরচা আরও ভালো হবে?';

  @override
  String get feedbackContact => 'ইমেল বা WhatsApp, উত্তর চাইলে (ঐচ্ছিক)';

  @override
  String get feedbackWhatsSent =>
      'অ্যাপের ভার্সন আর ফোনের সিস্টেম ভার্সনসহ পাঠানো হয়, আর কিছু না।';

  @override
  String get feedbackSend => 'পাঠান';

  @override
  String get feedbackEmail => 'বরং ইমেল করুন';

  @override
  String get feedbackThanks =>
      'ধন্যবাদ! আমাদের উত্তর আরও → আপনার বার্তা-তে দেখা যাবে।';

  @override
  String get feedbackQueued => 'সেভ হয়েছে। ইন্টারনেট এলে পাঠানো হবে।';

  @override
  String get feedbackFailed => 'পাঠানো যায়নি। আবার চেষ্টা করুন, বা ইমেল করুন।';

  @override
  String get feedbackTooMany =>
      'আপনি ইতিমধ্যে কয়েকটি বার্তা পাঠিয়েছেন। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get feedbackDuplicate => 'আপনি এই বার্তাটি আগেই পাঠিয়েছেন।';

  @override
  String get yourMessages => 'আপনার বার্তা';

  @override
  String get yourMessagesHint => 'খরচা টিমের উত্তর';

  @override
  String get yourMessagesNew => 'টিম উত্তর দিয়েছে';

  @override
  String get kharchaTeam => 'খরচা টিম';

  @override
  String get teamReplied => 'খরচা টিম উত্তর দিয়েছে';

  @override
  String get messageUpdated => 'আপনার বার্তায় নতুন খবর আছে';

  @override
  String get openMessages => 'খুলুন';

  @override
  String get messageYou => 'আপনি';

  @override
  String get stepSent => 'পাঠানো হয়েছে';

  @override
  String get stepSeen => 'দেখা হয়েছে';

  @override
  String get stepReplied => 'উত্তর দেওয়া হয়েছে';

  @override
  String get stepFixed => 'ঠিক হয়েছে';

  @override
  String get stepAdded => 'যোগ হয়েছে';

  @override
  String get stepDone => 'সম্পন্ন';

  @override
  String get stepClosed => 'বন্ধ';

  @override
  String get replyAction => 'উত্তর দিন';

  @override
  String get replyHint => 'উত্তর লিখুন…';

  @override
  String get replyFull =>
      'এই কথোপকথন পূর্ণ হয়েছে। মতামত পাঠান থেকে নতুন বার্তা পাঠান।';

  @override
  String get replyTooSoon =>
      'আবার উত্তর দেওয়ার আগে কয়েক সেকেন্ড অপেক্ষা করুন।';

  @override
  String get replyRefused => 'আপনার উত্তর পাঠানো যায়নি।';

  @override
  String get noMessages => 'এখনও কোনো বার্তা নেই';

  @override
  String get noMessagesBody =>
      'আরও → মতামত পাঠান থেকে আমাদের পরামর্শ বা সমস্যা পাঠান, আমাদের উত্তর এখানে দেখা যাবে।';

  @override
  String feedbackSubject(String kind) {
    return 'Kharcha feedback: $kind';
  }

  @override
  String get sendFileTitle => 'ফাইলটি আমাদের পাঠান';

  @override
  String get sendFileBody =>
      'যাতে আমরা দেখতে পারি কেন এটি ইমপোর্ট হয়নি এবং ঠিক করতে পারি। সিদ্ধান্ত আপনার; পাঠান না চাপা পর্যন্ত কিছু যায় না।';

  @override
  String get sendFileAction => 'পাঠান';

  @override
  String get sendFileConfirmTitle => 'ফাইলটি Kharcha টিমকে পাঠাবেন?';

  @override
  String get sendFileConfirmBody =>
      'ফাইলে আপনার এন্ট্রি আছে: নাম, টাকার পরিমাণ ও নোট। শুধু Kharcha টিম এটি খুলতে পারে। আমরা এটি শুধু এই ইমপোর্ট ঠিক করতে ব্যবহার করি, এবং ঠিক হলে মুছে ফেলি। আগে মোছাতে চাইলে মতামত পাঠান থেকে আমাদের লিখুন।';

  @override
  String get sendFileConfirm => 'ফাইল পাঠান';

  @override
  String get sendFileSending => 'পাঠানো হচ্ছে…';

  @override
  String get sendFileSent =>
      'পাঠানো হয়েছে। ধন্যবাদ, আমরা দেখে আপডেটে ঠিক করব।';

  @override
  String get sendFileQueued => 'আপনি অনলাইনে এলে পাঠানো হবে।';

  @override
  String get sendFileTooLarge =>
      'ফাইলটি এখান থেকে পাঠানোর জন্য অনেক বড় (4 MB-এর বেশি)। এটি ইমেল করুন।';

  @override
  String get sendFileFailed =>
      'পাঠানো যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get importKharchaBackup =>
      'এটি Kharcha-এর ব্যাকআপ। ব্যাকআপ ইমপোর্ট নয়, রিস্টোর করা হয়: রিস্টোর করলে অ্যাপে যা আছে তা ব্যাকআপ দিয়ে বদলে যায়।';

  @override
  String get restoreThisBackup => 'এই ব্যাকআপ রিস্টোর করুন';

  @override
  String get logo => 'লোগো';

  @override
  String get logoFromName => 'নাম থেকে';

  @override
  String logoFromNameFound(String bank) {
    return '$bank · নাম থেকে';
  }

  @override
  String get logoNoneFound => 'নামে কোনো ব্যাংক নেই: নিজে বেছে নিন';

  @override
  String get logoNone => 'লোগো নেই';

  @override
  String get logoPhoto => 'আপনার ছবি';

  @override
  String get logoChoosePhoto => 'ছবি থেকে বেছে নিন';

  @override
  String get logoOtherCountries => 'অন্যান্য দেশ';

  @override
  String get logoPhotoFailed =>
      'এই ছবিটি ব্যবহার করা গেল না। অন্য একটি চেষ্টা করুন।';

  @override
  String get warranties => 'ওয়ারেন্টি';

  @override
  String get warranty => 'ওয়ারেন্টি';

  @override
  String get warrantyNone => 'নেই';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মাস',
      one: '1 মাস',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বছর',
      one: '1 বছর',
    );
    return '$_temp0';
  }

  @override
  String get warrantyPickEnd => 'শেষ তারিখ বাছুন';

  @override
  String get warrantyItem => 'জিনিস';

  @override
  String get warrantyItemHint => 'ফ্রিজ, ফোন, এসি…';

  @override
  String get warrantyItemRequired => 'জিনিসের নাম লিখুন';

  @override
  String warrantyEndsRemind(String date) {
    return '$date তারিখে শেষ · আমরা 30 ও 7 দিন আগে মনে করিয়ে দেব';
  }

  @override
  String warrantyEnds(String date) {
    return '$date তারিখে শেষ';
  }

  @override
  String warrantyEndedOn(String date) {
    return '$date তারিখে শেষ হয়েছে';
  }

  @override
  String get warrantyEnded => 'শেষ';

  @override
  String get warrantyEndsToday => 'আজ শেষ';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন বাকি',
      one: '1 দিন বাকি',
    );
    return '$_temp0';
  }

  @override
  String get warrantyEndingSoon => 'শীঘ্রই শেষ হবে';

  @override
  String get warrantyActive => 'চালু';

  @override
  String warrantyUntil(String date) {
    return '$date পর্যন্ত';
  }

  @override
  String get addWarranty => 'ওয়ারেন্টি যোগ করুন';

  @override
  String get editWarranty => 'ওয়ারেন্টি এডিট';

  @override
  String get warrantyShop => 'দোকান';

  @override
  String get warrantyShopHint => 'কোথা থেকে কিনেছেন (ঐচ্ছিক)';

  @override
  String get warrantyBoughtOn => 'কেনার তারিখ';

  @override
  String get warrantyLength => 'ওয়ারেন্টির মেয়াদ';

  @override
  String get warrantyPrice => 'দাম (ঐচ্ছিক)';

  @override
  String get warrantyPhotos => 'ছবি';

  @override
  String get warrantyPhotosHint => 'রসিদ আর ওয়ারেন্টি কার্ড';

  @override
  String get addPhoto => 'ছবি যোগ করুন';

  @override
  String get warrantiesEmptyTitle => 'এখনও কোনো ওয়ারেন্টি নেই';

  @override
  String get warrantiesEmptyBody =>
      'প্রতিটি ওয়ারেন্টির শেষ তারিখ আর রসিদ এখানে রাখুন, শেষ হওয়ার আগে আমরা মনে করিয়ে দেব। কোনো খরচে \"আরও যোগ করুন\" থেকেও ওয়ারেন্টি যোগ করা যায়।';

  @override
  String get deleteWarrantyTitle => 'এই ওয়ারেন্টি ডিলিট করবেন?';

  @override
  String get deleteWarrantyBody => 'এর ছবিগুলোও ডিলিট হবে।';

  @override
  String get deleteLinkedWarrantyBody => 'খরচ আর তার রসিদ থেকে যাবে।';

  @override
  String get warrantyDeleted => 'ওয়ারেন্টি ডিলিট হয়েছে';

  @override
  String warrantyReminderTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ওয়ারেন্টি $days দিনে শেষ হচ্ছে',
      one: 'ওয়ারেন্টি কাল শেষ হচ্ছে',
    );
    return '$_temp0';
  }

  @override
  String warrantyReminderBody(String item, String date) {
    return '$item · $date তারিখে শেষ';
  }

  @override
  String warrantyEndingCount(int count) {
    return '$countটি শীঘ্রই শেষ';
  }

  @override
  String get warrantyFromExpenseHint => 'ছবি আসে খরচের রসিদ থেকে।';

  @override
  String get arrangeHome => 'হোম সাজান';

  @override
  String get arrangeHomeHint => 'হ্যান্ডেল ধরে অংশ সরান, বা লুকান';

  @override
  String get homeHide => 'লুকান';

  @override
  String homeMove(String section) {
    return '$section সরান';
  }

  @override
  String get addToHome => 'হোমে যোগ করুন';

  @override
  String get homeAllShown => 'সবকিছু হোমে আছে।';

  @override
  String get homeReset => 'আগের মতো';

  @override
  String get homeSectionSummary => 'নিট সম্পদ কার্ড';

  @override
  String get homeSectionQuickActions => 'দ্রুত বোতাম';

  @override
  String get spendingByCategory => 'ক্যাটাগরি অনুযায়ী খরচ';

  @override
  String get warrantiesEndingSoon => 'শীঘ্রই শেষ হওয়া ওয়ারেন্টি';

  @override
  String get homeAboutSummary => 'নিট সম্পদ, আয় ও খরচ, বাজেট';

  @override
  String get homeAboutQuickActions => 'দ্রুত এন্ট্রি যোগের বোতাম';

  @override
  String get homeAboutAccounts => 'প্রতিটি অ্যাকাউন্ট ও তার ব্যালেন্স';

  @override
  String get homeAboutAttention => 'সীমার কাছে বাজেট, পরিশোধ, ধার';

  @override
  String get homeAboutRecent => 'আপনার সাম্প্রতিক এন্ট্রি';

  @override
  String get homeAboutSpending => 'মাসের খরচ, বড়টা আগে';

  @override
  String get homeAboutPeople => 'কে আপনাকে দেবে, আপনি কাকে দেবেন';

  @override
  String homeAboutWarranties(int days) {
    return '$days দিনের মধ্যে শেষ';
  }

  @override
  String get homeAboutToPay => 'যা এখনো দিতে হবে, আগেরটা আগে';

  @override
  String get homeAboutRecurring => 'পরের পুনরাবৃত্ত পেমেন্ট';

  @override
  String get homeAboutBudgets => 'এই মাসে প্রতিটি ক্যাটাগরির বাজেট';

  @override
  String get homeSectionEmpty => 'এখন এখানে কিছু নেই';

  @override
  String get quickActionsChoose => 'বাছুন';

  @override
  String quickActionsAtLeast(int count) {
    return 'অন্তত $countটি রাখুন';
  }

  @override
  String get homeMoveHandle => 'সরান';

  @override
  String get arrangeIntroTitle => 'নতুন: হোম নিজের মতো সাজান';

  @override
  String get arrangeIntroBody =>
      'হোম সাজান-এ ট্যাপ করুন, বা কোনো অংশ চেপে ধরুন: অংশ সরান, লুকান, আর খরচ, মানুষ ও ওয়ারেন্টির মতো নতুন অংশ যোগ করুন।';

  @override
  String get tryIt => 'চেষ্টা করুন';

  @override
  String get duplicate => 'কপি করুন';

  @override
  String get duplicateEllipsis => 'কপি করুন…';

  @override
  String get duplicateHint =>
      'একটি কপি খোলে, যাতে আগে তারিখ বা অন্য কিছু বদলাতে পারেন';

  @override
  String duplicateNote(String date) {
    return '$date-এর এন্ট্রির কপি';
  }

  @override
  String get addAgainToday => 'আজ আবার যোগ করুন';

  @override
  String get addAgainTodayHint =>
      'আজকের তারিখে একটি কপি সেভ হয়, আনডুও করতে পারেন';

  @override
  String get addedAgain => 'আজকের জন্য আবার যোগ হলো';

  @override
  String get compactLists => 'কমপ্যাক্ট তালিকা';

  @override
  String get compactListsHint =>
      'ছোট সারি, যাতে স্ক্রিনে বেশি এন্ট্রি দেখা যায়';

  @override
  String get homeCard => 'হোম কার্ড';

  @override
  String get homeCardGreen => 'সবুজ';

  @override
  String get homeCardDeep => 'গাঢ় সবুজ';

  @override
  String addToAccount(String account) {
    return '$account-এ যোগ করুন';
  }

  @override
  String get addHere => 'এখানে যোগ করুন';

  @override
  String get calculator => 'ক্যালকুলেটর';

  @override
  String calculatorUse(String amount) {
    return '$amount ব্যবহার করুন';
  }

  @override
  String get currencyCommon => 'সাধারণ';

  @override
  String get currencyAll => 'সব মুদ্রা';

  @override
  String get fileNotOpened =>
      'ফাইলটি খোলা গেল না। এটি Google Drive বা অন্য কোনো অ্যাপে থাকলে আগে ফোনে ডাউনলোড করুন, তারপর আবার বেছে নিন।';
}

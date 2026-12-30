// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'خرچہ';

  @override
  String get greetingMorning => 'صبح بخیر';

  @override
  String get greetingAfternoon => 'سہ پہر بخیر';

  @override
  String get greetingEvening => 'شام بخیر';

  @override
  String get navHome => 'ہوم';

  @override
  String get navTransactions => 'لین دین';

  @override
  String get navAdd => 'شامل کریں';

  @override
  String get navReports => 'رپورٹس';

  @override
  String get navMore => 'مزید';

  @override
  String get addTransactionTitle => 'لین دین شامل کریں';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get homeEmpty => 'آپ کا مہینہ ایک نظر میں: بیلنس، بجٹ اور حالیہ خرچ۔';

  @override
  String get transactionsEmpty => 'ہر خرچ، آمدنی اور منتقلی، دن کے حساب سے۔';

  @override
  String get reportsEmpty =>
      'کسی بھی تاریخ کی حد کے چارٹس، پوری ہسٹری کے ساتھ۔';

  @override
  String get addEmpty => 'تین ٹیپ میں خرچ درج کریں۔';

  @override
  String get settingsAppearance => 'ظاہری شکل';

  @override
  String get settingsTitle => 'سیٹنگز';

  @override
  String get settingsHint => 'یاد دہانیاں، کرنسی، پرائیویسی، تھیم، زبان';

  @override
  String get settingsMoney => 'رقم';

  @override
  String get settingsPrivacy => 'پرائیویسی';

  @override
  String get backupAndData => 'بیک اپ اور ڈیٹا';

  @override
  String get yourData => 'آپ کا ڈیٹا';

  @override
  String backedUpDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن پہلے بیک اپ ہوا',
      one: 'کل بیک اپ ہوا',
      zero: 'آج بیک اپ ہوا',
    );
    return '$_temp0';
  }

  @override
  String budgetUsed(int pct) {
    return '$pct% استعمال';
  }

  @override
  String get budgetUsedShort => 'استعمال';

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بجٹ',
      one: '1 بجٹ',
    );
    return '$_temp0';
  }

  @override
  String get typeExpense => 'خرچ';

  @override
  String get typeIncome => 'آمدنی';

  @override
  String get typeTransfer => 'منتقلی';

  @override
  String get actionLoan => 'ادھار';

  @override
  String get actionInvest => 'سرمایہ کاری';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get done => 'مکمل';

  @override
  String get clear => 'صاف کریں';

  @override
  String get cancel => 'منسوخ';

  @override
  String get undo => 'واپس لیں';

  @override
  String get edit => 'ترمیم';

  @override
  String get delete => 'حذف کریں';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String get deleted => 'لین دین حذف ہو گیا';

  @override
  String get noCategory => 'کوئی زمرہ نہیں';

  @override
  String get category => 'زمرہ';

  @override
  String get account => 'اکاؤنٹ';

  @override
  String get fromAccount => 'سے';

  @override
  String get toAccount => 'کو';

  @override
  String get paidFrom => 'کس اکاؤنٹ سے';

  @override
  String get receivedIn => 'کس اکاؤنٹ میں';

  @override
  String get whenLabel => 'کب';

  @override
  String get otherDay => 'کوئی اور';

  @override
  String get pickDay => 'دن چنیں';

  @override
  String get addMore => 'مزید شامل کریں';

  @override
  String get date => 'تاریخ';

  @override
  String get note => 'نوٹ';

  @override
  String get notePlaceholder => 'نوٹ لکھیں';

  @override
  String get tags => 'ٹیگز';

  @override
  String get tagsHint => 'کوما سے الگ کریں، مثلاً دفتر، کھانا';

  @override
  String get receipts => 'رسیدیں';

  @override
  String get addReceipt => 'رسید شامل کریں';

  @override
  String get takePhoto => 'تصویر لیں';

  @override
  String get chooseFromGallery => 'گیلری سے منتخب کریں';

  @override
  String get receives => 'وصول';

  @override
  String rateLabel(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get today => 'آج';

  @override
  String get yesterday => 'کل';

  @override
  String get problemAmount => 'رقم درج کریں';

  @override
  String get problemAccount => 'اکاؤنٹ منتخب کریں';

  @override
  String get problemDestination => 'منتخب کریں کہ رقم کہاں جائے';

  @override
  String get problemSameAccount => 'دو مختلف اکاؤنٹ منتخب کریں';

  @override
  String get problemConversion => 'وصول ہونے والی رقم درج کریں';

  @override
  String get receiptFailed =>
      'یہ تصویر شامل نہیں ہو سکی۔ کوئی اور تصویر آزمائیں۔';

  @override
  String get search => 'تلاش';

  @override
  String get searchHint => 'نوٹ، رقم، زمرہ یا ٹیگ';

  @override
  String get filterType => 'قسم';

  @override
  String get filter => 'فلٹر';

  @override
  String get clearFilters => 'فلٹر ہٹائیں';

  @override
  String get kindAll => 'سب';

  @override
  String get kindExpenses => 'اخراجات';

  @override
  String get kindTransfers => 'منتقلیاں';

  @override
  String get noEntriesThisMonth => 'اس مہینے کچھ نہیں';

  @override
  String get noEntriesThisMonthBody => 'اس مہینے کے اندراجات یہاں نظر آئیں گے۔';

  @override
  String get showPeriod => 'دکھائیں';

  @override
  String get pickMonth => 'مہینہ چنیں…';

  @override
  String get filterAccount => 'اکاؤنٹ';

  @override
  String get filterCategory => 'زمرہ';

  @override
  String get filterTag => 'ٹیگ';

  @override
  String get noTransactions => 'ابھی کوئی لین دین نہیں';

  @override
  String get noTransactionsBody => 'اپنا پہلا خرچ درج کرنے کے لیے + دبائیں۔';

  @override
  String get noMatches => 'کچھ نہیں ملا';

  @override
  String get noMatchesBody => 'کوئی اور تلاش آزمائیں یا فلٹر صاف کریں۔';

  @override
  String get addTransaction => 'لین دین شامل کریں';

  @override
  String get editTransaction => 'لین دین میں ترمیم';

  @override
  String get transferTitle => 'منتقلی';

  @override
  String get exchangeRate => 'شرح تبادلہ';

  @override
  String get accounts => 'اکاؤنٹس';

  @override
  String get addAccount => 'اکاؤنٹ شامل کریں';

  @override
  String get accountsAsGrid => 'گرڈ میں دکھائیں';

  @override
  String get accountsAsRow => 'ایک قطار میں دکھائیں';

  @override
  String get newAccount => 'نیا اکاؤنٹ';

  @override
  String get editAccount => 'اکاؤنٹ میں ترمیم';

  @override
  String get accountName => 'نام';

  @override
  String get accountType => 'قسم';

  @override
  String get currency => 'کرنسی';

  @override
  String get openingBalance => 'ابتدائی بیلنس';

  @override
  String get excludeFromTotal => 'کل مالیت میں شامل نہ کریں';

  @override
  String get excludeFromTotalHint => 'بچت یا وہ رقم جس سے آپ خرچ نہیں کرتے';

  @override
  String get archive => 'آرکائیو کریں';

  @override
  String get archived => 'آرکائیو';

  @override
  String get restore => 'بحال کریں';

  @override
  String get netWorth => 'کل مالیت';

  @override
  String get netWorthLoans => 'ادھار شامل کریں';

  @override
  String get netWorthLoansHint =>
      'جو لوگوں نے آپ کو دینے ہیں، منفی جو آپ نے انہیں دینے ہیں';

  @override
  String get custom => 'اپنی مرضی کا';

  @override
  String get customHint => 'کوئی اور بینک، والیٹ یا نقد';

  @override
  String duplicateAccountName(String name) {
    return '$name نام کا اکاؤنٹ پہلے سے موجود ہے';
  }

  @override
  String get nameRequired => 'نام درج کریں';

  @override
  String get invalidAmount => 'درست رقم درج کریں';

  @override
  String get notInTotal => 'کل میں شامل نہیں';

  @override
  String get accountTypeCash => 'نقد';

  @override
  String get accountTypeBank => 'بینک';

  @override
  String get accountTypeWallet => 'والیٹ';

  @override
  String get accountTypeCard => 'کارڈ';

  @override
  String get accountTypeSavings => 'بچت';

  @override
  String get chooseAccount => 'اکاؤنٹ منتخب کریں';

  @override
  String get chooseCategory => 'زمرہ منتخب کریں';

  @override
  String get thisCycle => 'یہ مہینہ';

  @override
  String get income => 'آمدنی';

  @override
  String get spent => 'خرچ';

  @override
  String get spentThisMonth => 'اس مہینے کا خرچ';

  @override
  String spentIn(String period) {
    return 'خرچ · $period';
  }

  @override
  String get gotIt => 'ٹھیک ہے';

  @override
  String get recent => 'حالیہ';

  @override
  String get needsAttention => 'توجہ طلب';

  @override
  String overdueCount(int count) {
    return '$count کی تاریخ گزر گئی';
  }

  @override
  String get seeAll => 'سب دیکھیں';

  @override
  String get hideBalances => 'بیلنس چھپائیں';

  @override
  String get showBalances => 'بیلنس دکھائیں';

  @override
  String get yourMoney => 'آپ کا پیسہ';

  @override
  String get accountArchived => 'اکاؤنٹ آرکائیو ہو گیا';

  @override
  String get saveExpense => 'خرچ محفوظ کریں';

  @override
  String get saveIncome => 'آمدنی محفوظ کریں';

  @override
  String get saveTransfer => 'منتقلی محفوظ کریں';

  @override
  String get allCategories => 'سب';

  @override
  String tagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹیگز',
      one: '1 ٹیگ',
    );
    return '$_temp0';
  }

  @override
  String receiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسیدیں',
      one: '1 رسید',
    );
    return '$_temp0';
  }

  @override
  String get receipt => 'رسید';

  @override
  String get budgets => 'بجٹ';

  @override
  String get overallBudget => 'مجموعی';

  @override
  String get overallBudgetHint => 'اس مہینے کا سارا خرچ';

  @override
  String get addBudget => 'بجٹ شامل کریں';

  @override
  String get setBudget => 'بجٹ مقرر کریں';

  @override
  String get editBudget => 'بجٹ میں ترمیم';

  @override
  String get removeBudget => 'بجٹ ہٹائیں';

  @override
  String get copyLastMonth => 'پچھلے مہینے سے نقل کریں';

  @override
  String copiedBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بجٹ نقل ہو گئے',
      one: '1 بجٹ نقل ہو گیا',
      zero: 'پچھلے مہینے کوئی بجٹ نہیں تھا',
    );
    return '$_temp0';
  }

  @override
  String get noBudgets => 'ابھی کوئی بجٹ نہیں';

  @override
  String get noBudgetsBody =>
      'مہینے یا کسی زمرے کی حد مقرر کریں اور خرچ کے ساتھ اسے بھرتے دیکھیں۔';

  @override
  String budgetLeft(String amount) {
    return '$amount باقی';
  }

  @override
  String budgetOver(String amount) {
    return '$amount زیادہ';
  }

  @override
  String get budgetLimit => 'ماہانہ حد';

  @override
  String get previousCycle => 'پچھلا مہینہ';

  @override
  String get nextCycle => 'اگلا مہینہ';

  @override
  String get people => 'لوگ';

  @override
  String get youllReceive => 'آپ کو ملنے ہیں';

  @override
  String get youOwe => 'آپ نے دینے ہیں';

  @override
  String get addPerson => 'شخص شامل کریں';

  @override
  String get personName => 'نام';

  @override
  String get person => 'شخص';

  @override
  String get choosePerson => 'شخص منتخب کریں';

  @override
  String get noPeople => 'ابھی کوئی ادھار نہیں';

  @override
  String get noPeopleBody =>
      'کسی ایسے شخص کو شامل کریں جسے آپ ادھار دیتے یا جس سے لیتے ہیں۔';

  @override
  String get owesYou => 'آپ کو دینے ہیں';

  @override
  String get youOweThem => 'آپ نے دینے ہیں';

  @override
  String get startingBalance => 'ابتدائی بیلنس';

  @override
  String get startingBalanceOptional => 'ابتدائی بیلنس (اختیاری)';

  @override
  String get startingBalanceHint =>
      'جو رقم پہلے سے ایک دوسرے کی بنتی تھی۔ اس سے کسی اکاؤنٹ پر اثر نہیں پڑتا۔';

  @override
  String get theyOweMe => 'مجھے ملنے ہیں';

  @override
  String get iOweThem => 'میں نے دینے ہیں';

  @override
  String get owedYouBefore => 'آپ کو ملنے تھے';

  @override
  String get youOwedBefore => 'آپ نے دینے تھے';

  @override
  String get startingBalanceDeleted => 'ابتدائی بیلنس ہٹا دیا گیا';

  @override
  String get settled => 'حساب برابر';

  @override
  String get iGave => 'میں نے دیے';

  @override
  String get iReceived => 'میں نے لیے';

  @override
  String get settleUp => 'حساب برابر کریں';

  @override
  String get typeUdhaar => 'ادھار';

  @override
  String get saveUdhaar => 'ادھار محفوظ کریں';

  @override
  String duplicatePersonName(String name) {
    return '$name پہلے سے آپ کے لوگوں میں ہے';
  }

  @override
  String get removePerson => 'شخص ہٹائیں';

  @override
  String get personRemoved => 'شخص ہٹا دیا گیا';

  @override
  String get noLedger => 'ابھی کوئی اندراج نہیں';

  @override
  String get noLedgerBody => 'دی یا لی گئی رقم درج کریں۔';

  @override
  String get problemPerson => 'شخص منتخب کریں';

  @override
  String get problemCategory => 'زمرہ منتخب کریں';

  @override
  String get repeat => 'دہرائیں';

  @override
  String get repeatNever => 'کبھی نہیں';

  @override
  String get repeatDaily => 'روزانہ';

  @override
  String get repeatWeekly => 'ہفتہ وار';

  @override
  String get repeatMonthly => 'ماہانہ';

  @override
  String get repeatYearly => 'سالانہ';

  @override
  String get remindMe => 'یاد دہانی';

  @override
  String get remindMeHint => 'مقررہ تاریخ پر اطلاع';

  @override
  String get recurring => 'بار بار';

  @override
  String get noRecurring => 'ابھی کچھ نہیں دہرایا جا رہا';

  @override
  String get noRecurringBody => 'اندراج کرتے وقت دہرائیں دبائیں۔';

  @override
  String nextOn(String date) {
    return 'اگلا: $date';
  }

  @override
  String get stopRepeating => 'دہرانا بند کریں';

  @override
  String get stoppedRepeating => 'دہرانا بند ہو گیا';

  @override
  String get reminderTitle => 'آج واجب الادا';

  @override
  String get toPayReminderTitle => 'آج واجب الادا · ادا کرنا ہے';

  @override
  String get toPayRemindTooLate => 'آج صبح کی یاد دہانی کا وقت گزر چکا ہے';

  @override
  String reminderBody(String what, String amount) {
    return '$what · $amount';
  }

  @override
  String get remindersSection => 'یاد دہانیاں';

  @override
  String get dailyReminder => 'خرچ لکھنا یاد دلائیں';

  @override
  String get dailyReminderHint => 'صرف اُن دنوں جب آپ نے کچھ نہ لکھا ہو';

  @override
  String get dailyReminderTime => 'وقت';

  @override
  String get dailyReminderTimeLearned => 'جس وقت آپ عموماً لکھتے ہیں، اُس سے';

  @override
  String get dailyReminderTimeFixed => 'ہر روز ایک ہی وقت';

  @override
  String get dailyReminderTimeTitle => 'یاد دہانی کا وقت';

  @override
  String get dailyReminderAutomatic => 'خودکار';

  @override
  String dailyReminderAutomaticLearned(String time) {
    return 'تقریباً $time، جس وقت آپ عموماً لکھتے ہیں اُس سے';
  }

  @override
  String dailyReminderAutomaticDefault(String time) {
    return '$time، جب تک معلوم نہ ہو کہ آپ عموماً کب لکھتے ہیں';
  }

  @override
  String get dailyReminderPick => 'وقت چنیں…';

  @override
  String get notificationsOff => 'خرچہ کی اطلاعات بند ہیں';

  @override
  String get notificationsOffHint =>
      'آپ کا فون انہیں روک رہا ہے، اس لیے یاد دہانیاں نہیں آ سکتیں';

  @override
  String get allow => 'اجازت دیں';

  @override
  String get nudgeFirstTitle => 'آج سے شروع کریں';

  @override
  String get nudgeFirstBody => 'اپنا پہلا خرچ لکھیں۔ بس چند سیکنڈ لگتے ہیں۔';

  @override
  String get nudgeDailyTitle => 'آج کچھ خرچ کیا؟';

  @override
  String get nudgeDailyBody => 'ابھی لکھ لیں، اس سے پہلے کہ بھول جائیں۔';

  @override
  String get nudgeDailyTitle2 => 'آج کا خرچ';

  @override
  String get nudgeDailyBody2 => 'ایک چھوٹا سا اندراج آپ کا بجٹ درست رکھتا ہے۔';

  @override
  String nudgeLapsedTitle(String day) {
    return '$day سے کچھ نہیں لکھا';
  }

  @override
  String get nudgeLapsedBody => 'ایک منٹ میں پورا کر لیں: کیا خرچ کیا؟';

  @override
  String get nudgeLapsedTitle2 => 'آپ کا بجٹ آپ کا منتظر ہے';

  @override
  String get nudgeLapsedBody2 =>
      'ہفتے کا خرچ لکھیں اور دیکھیں آپ کہاں کھڑے ہیں۔';

  @override
  String get nudgeLapsedTitle3 => 'اب بھی حساب رکھ رہے ہیں؟';

  @override
  String get nudgeLapsedBody3 =>
      'جو خرچ کیا وہ لکھیں، یا سیٹنگز میں یہ یاد دہانیاں بند کر دیں۔';

  @override
  String get recurringEntry => 'دہرائی جانے والی ادائیگی';

  @override
  String get monthStart => 'مہینہ شروع ہوتا ہے';

  @override
  String monthStartDay(int day) {
    return '$day تاریخ';
  }

  @override
  String get monthStartHint =>
      'آپ کا مہینہ کب شروع ہو: کوئی تاریخ یا آخری کاروباری دن';

  @override
  String get periodDay => 'دن';

  @override
  String get periodWeek => 'ہفتہ';

  @override
  String get periodMonth => 'مہینہ';

  @override
  String get periodYear => 'سال';

  @override
  String get periodCustom => 'اپنی مرضی';

  @override
  String get customRange => 'اپنی تاریخیں…';

  @override
  String get kindSpending => 'اخراجات';

  @override
  String get whereItWent => 'پیسہ کہاں گیا';

  @override
  String get whereItCameFrom => 'پیسہ کہاں سے آیا';

  @override
  String moreCategories(int count) {
    return '$count مزید';
  }

  @override
  String get dayByDay => 'دن بہ دن';

  @override
  String get monthByMonth => 'مہینہ بہ مہینہ';

  @override
  String get yearByYear => 'سال بہ سال';

  @override
  String avgPerDay(String amount) {
    return 'اوسط $amount روزانہ';
  }

  @override
  String avgPerMonth(String amount) {
    return 'اوسط $amount ماہانہ';
  }

  @override
  String avgPerYear(String amount) {
    return 'اوسط $amount سالانہ';
  }

  @override
  String changeVs(int pct, String period) {
    return '$period کے مقابلے $pct%';
  }

  @override
  String sameAs(String period) {
    return '$period جتنا';
  }

  @override
  String get periodAll => 'سب';

  @override
  String get allTime => 'تمام وقت';

  @override
  String get previousPeriod => 'پچھلا';

  @override
  String get nextPeriod => 'اگلا';

  @override
  String get balanceTrend => 'بیلنس';

  @override
  String get other => 'دیگر';

  @override
  String get noActivity => 'اس مدت میں کوئی لین دین نہیں';

  @override
  String get noActivityBody => 'کوئی اور مدت آزمائیں یا فلٹر صاف کریں۔';

  @override
  String get export => 'برآمد';

  @override
  String get exportScope => 'کیا برآمد کرنا ہے';

  @override
  String get exportView => 'یہ منظر';

  @override
  String get exportAll => 'سب کچھ';

  @override
  String get exportFormat => 'فارمیٹ';

  @override
  String get formatExcel => 'Excel';

  @override
  String get formatCsv => 'CSV';

  @override
  String get share => 'شیئر کریں';

  @override
  String get saveToDevice => 'فون میں محفوظ کریں';

  @override
  String savedFile(String name) {
    return '$name محفوظ ہو گئی';
  }

  @override
  String get exportFailed => 'فائل نہیں بن سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get exportHint =>
      'Hysab Kytab جیسے کالم، تاکہ آپ کبھی بھی واپس درآمد کر سکیں۔';

  @override
  String get exportAllSubtitle => 'آپ کی پوری تاریخ Excel یا CSV میں';

  @override
  String get eraseAll => 'تمام ڈیٹا مٹائیں';

  @override
  String get eraseAllHint =>
      'نئے سرے سے شروع کریں، مثلاً دوبارہ امپورٹ سے پہلے';

  @override
  String get eraseAllTitle => 'تمام ڈیٹا مٹا دیں؟';

  @override
  String get eraseAllMessage =>
      'اس فون سے ہر اندراج، اکاؤنٹ، شخص، بجٹ اور رسید مٹ جائے گی اور خرچہ نئے سرے سے شروع ہوگا۔ آپ کی سیٹنگز رہیں گی۔ اگر بعد میں ضرورت پڑ سکتی ہے تو پہلے بیک اپ لے لیں۔';

  @override
  String get eraseAllConfirm => 'سب کچھ مٹائیں';

  @override
  String get eraseAllDone => 'سب کچھ مٹا دیا گیا';

  @override
  String ofTotal(int percent) {
    return 'کل کا $percent%';
  }

  @override
  String get exportEverything => 'سب کچھ برآمد کریں';

  @override
  String get lastBackup => 'آخری بیک اپ';

  @override
  String lastBackupAt(String date, String place) {
    return '$date · $place';
  }

  @override
  String get noBackupYet => 'ابھی کوئی بیک اپ نہیں';

  @override
  String get noBackupBody =>
      'ابھی بیک اپ بنائیں تاکہ فون گم یا ری سیٹ ہونے پر بھی ریکارڈ محفوظ رہے۔';

  @override
  String get placeFile => 'فائل';

  @override
  String get placeDrive => 'گوگل ڈرائیو';

  @override
  String get placeDevice => 'یہ فون';

  @override
  String get backupNow => 'ابھی بیک اپ بنائیں';

  @override
  String get backupToFile => 'بیک اپ فائل میں محفوظ کریں';

  @override
  String get backupToFileHint => 'کہیں بھی رکھیں: ڈاؤن لوڈز، یو ایس بی، ای میل';

  @override
  String get backupToDrive => 'گوگل ڈرائیو پر بیک اپ';

  @override
  String get backupToDriveHint =>
      'آپ کی اپنی ڈرائیو میں “Kharcha Backups” فولڈر میں';

  @override
  String get encryptBackup => 'پاس فریز سے محفوظ کریں';

  @override
  String get encryptHint => 'AES-256۔ بھولا ہوا پاس فریز واپس نہیں مل سکتا۔';

  @override
  String get passphrase => 'پاس فریز';

  @override
  String get passphraseHint => 'کم از کم 6 حروف';

  @override
  String get backupSaved => 'بیک اپ محفوظ ہو گیا';

  @override
  String get backupUploaded => 'گوگل ڈرائیو پر بیک اپ ہو گیا';

  @override
  String get backupFailed =>
      'بیک اپ مکمل نہیں ہوا۔ آپ کا ڈیٹا محفوظ ہے، دوبارہ کوشش کریں۔';

  @override
  String get autoBackupSection => 'خودکار';

  @override
  String get autoBackup => 'ہفتہ وار بیک اپ';

  @override
  String get autoBackupHint =>
      'ڈرائیو منسلک ہو تو وہاں، اور ایک کاپی اس فون پر';

  @override
  String get wifiOnly => 'صرف وائی فائی';

  @override
  String get wifiOnlyHint => 'ڈرائیو بیک اپ کے لیے موبائل ڈیٹا استعمال نہ کریں';

  @override
  String get driveConnect => 'گوگل ڈرائیو منسلک کریں';

  @override
  String get driveConnectHint => 'خرچہ صرف اپنے بنائے ہوئے بیک اپ دیکھ سکتا ہے';

  @override
  String get driveDisconnect => 'منقطع کریں';

  @override
  String get driveUnavailable =>
      'اس ورژن میں گوگل ڈرائیو دستیاب نہیں۔ فائل بیک اپ ہر جگہ کام کرتا ہے۔';

  @override
  String get driveFailed =>
      'گوگل ڈرائیو تک رسائی نہیں ہوئی۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get restoreSection => 'بحالی';

  @override
  String get restoreFromFile => 'فائل سے بحال کریں';

  @override
  String get restoreFromDrive => 'گوگل ڈرائیو سے بحال کریں';

  @override
  String get restoreFromDevice => 'اس فون پر موجود کاپیاں';

  @override
  String get restoreFromDeviceHint =>
      'ہر ہفتے اور امپورٹ یا بحالی سے پہلے خود بنتی ہیں';

  @override
  String get noBackupsFound => 'کوئی بیک اپ نہیں ملا';

  @override
  String get restoreTitle => 'بحالی';

  @override
  String get restoreMade => 'بنایا گیا';

  @override
  String get restoreEntries => 'اندراجات';

  @override
  String get restoreDates => 'تاریخیں';

  @override
  String get restoreApp => 'ایپ ورژن';

  @override
  String get encryptedBackup => 'پاس فریز سے محفوظ';

  @override
  String get restoreMode => 'کیسے بحال کریں';

  @override
  String get modeReplace => 'تبدیل کریں';

  @override
  String get modeReplaceHint => 'اس فون کا ڈیٹا بیک اپ سے بدل دیا جائے گا۔';

  @override
  String get modeMerge => 'ملائیں';

  @override
  String get modeMergeHint =>
      'اس فون کا ڈیٹا رکھیں اور بیک اپ سے جو نہیں ہے وہ شامل کریں۔ ایک جیسے اندراج میں نئی تبدیلی رہے گی۔';

  @override
  String get restoreReplaceButton => 'میرا ڈیٹا تبدیل کریں';

  @override
  String get restoreMergeButton => 'میرے ڈیٹا میں ملائیں';

  @override
  String get safetyCopyNote =>
      'پہلے آپ کے موجودہ ڈیٹا کی ایک کاپی اس فون پر رکھی جاتی ہے۔';

  @override
  String get restoring => 'بحال ہو رہا ہے…';

  @override
  String get restoreDone => 'بحالی مکمل';

  @override
  String get restoreVerified =>
      'ہر فائل کا چیک سم درست نکلا اور ڈیٹا بیس کی جانچ کامیاب رہی۔';

  @override
  String restoreSummary(int accounts, int entries, int receipts) {
    return '$accounts اکاؤنٹس · $entries اندراجات · $receipts رسیدیں';
  }

  @override
  String get failNotBackup => 'یہ خرچہ بیک اپ فائل نہیں ہے۔';

  @override
  String get failNewer =>
      'یہ بیک اپ نئے خرچہ ورژن کا ہے۔ ایپ اپ ڈیٹ کر کے دوبارہ کوشش کریں۔';

  @override
  String get failPassphrase => 'اس پاس فریز سے یہ بیک اپ نہیں کھلا۔';

  @override
  String get failDamaged =>
      'یہ بیک اپ خراب ہے: چیک سم میل نہیں کھاتا۔ آپ کا ڈیٹا محفوظ ہے۔';

  @override
  String get failIntegrity =>
      'اس بیک اپ کا ڈیٹا بیس خراب ہے۔ آپ کا ڈیٹا محفوظ ہے۔';

  @override
  String get failConflict =>
      'یہ بیک اپ ملایا نہیں جا سکا۔ آپ کا ڈیٹا محفوظ ہے؛ تبدیل کریں آزمائیں۔';

  @override
  String get importTitle => 'امپورٹ';

  @override
  String get importTile => 'حساب کتاب سے امپورٹ';

  @override
  String get importTileHint => 'خرچہ ایکسپورٹ اور دوسری CSV فائلیں بھی';

  @override
  String get importIntro =>
      'حساب کتاب میں More → Export → Export All کھولیں، پھر وہ فائل یہاں منتخب کریں۔ خرچہ ایکسپورٹ اور دوسری ایپس کی CSV فائلیں بھی چلتی ہیں۔';

  @override
  String get chooseFile => 'فائل منتخب کریں';

  @override
  String get reading => 'پڑھا جا رہا ہے…';

  @override
  String get importUnreadable =>
      'یہ فائل نہیں پڑھی جا سکی۔ ایکسل (.xls, .xlsx) یا CSV فائل منتخب کریں۔';

  @override
  String get importEmpty => 'اس فائل میں کوئی اندراج نہیں ملا۔';

  @override
  String get importBackupFile =>
      'یہ کسی ایپ کا بیک اپ (.db) ہے جو امپورٹ نہیں ہو سکتا۔ حساب کتاب میں More → Export → Export All سے Excel فائل بنائیں، پھر وہ فائل یہاں منتخب کریں۔';

  @override
  String get importEncrypted =>
      'یہ فائل پاس ورڈ سے محفوظ ہے۔ اسے Excel یا Google Sheets میں کھولیں، پاس ورڈ کے بغیر ایک کاپی محفوظ کریں، پھر وہ کاپی یہاں منتخب کریں۔';

  @override
  String get mapColumns => 'کالم ملائیں';

  @override
  String get mapColumnsHint =>
      'بتائیں کون سا کالم کیا ہے۔ ٹائپ کالم نہ ہو تو منفی رقم خرچ سمجھی جائے گی۔';

  @override
  String get colAmount => 'رقم';

  @override
  String get colType => 'قسم';

  @override
  String get notInFile => 'فائل میں نہیں';

  @override
  String get dateOrder => 'تاریخ کی ترتیب';

  @override
  String get defaultAccount => 'بغیر اکاؤنٹ والی قطاروں کا اکاؤنٹ';

  @override
  String get continueLabel => 'جاری رکھیں';

  @override
  String get importReady => 'امپورٹ کے لیے تیار';

  @override
  String importNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نئے اندراجات',
      one: '1 نیا اندراج',
      zero: 'کوئی نیا اندراج نہیں',
    );
    return '$_temp0';
  }

  @override
  String importAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پہلے سے موجود',
      one: '1 پہلے سے موجود',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطاریں دیکھ لیں',
      one: '1 قطار دیکھ لیں',
    );
    return '$_temp0';
  }

  @override
  String warnUnreadable(int row) {
    return 'قطار $row: تاریخ یا رقم نہیں پڑھی جا سکی، چھوڑ دی گئی';
  }

  @override
  String warnUnpaired(int row, String account) {
    return 'قطار $row: بغیر جوڑ کی منتقلی، $account پر ایڈجسٹمنٹ کے طور پر رکھی گئی';
  }

  @override
  String warnZeroAmount(int row) {
    return 'قطار $row: رقم 0 ہے، چھوڑ دی گئی';
  }

  @override
  String warnNoAccount(int row, String account) {
    return 'قطار $row: اکاؤنٹ کا نام نہیں، $account میں رکھی گئی';
  }

  @override
  String warnNoDate(int row, String tag) {
    return 'قطار $row: فائل میں تاریخ نہیں، اس لیے اوپر والی قطار کی تاریخ پر رکھی گئی، ٹیگ $tag';
  }

  @override
  String get tagDateMissing => 'تاریخ نہیں';

  @override
  String get namesTitle => 'اکاؤنٹس اور لوگ';

  @override
  String get namesHint =>
      'حساب کتاب لوگوں کو اکاؤنٹ کے طور پر رکھتا ہے۔ جو شخص ہے اسے نشان زد کریں، اس کی منتقلیاں ادھار بن جائیں گی۔';

  @override
  String get roleAccount => 'اکاؤنٹ';

  @override
  String get rolePerson => 'شخص';

  @override
  String get nameExisting => 'پہلے سے خرچہ میں';

  @override
  String nameEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اندراجات',
      one: '1 اندراج',
      zero: 'صرف ابتدائی بیلنس',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'امپورٹ کریں';

  @override
  String get importing => 'امپورٹ ہو رہا ہے…';

  @override
  String get importDone => 'امپورٹ مکمل';

  @override
  String get reportImported => 'امپورٹ ہوئے';

  @override
  String get reportDuplicates => 'پہلے سے موجود';

  @override
  String get reportSkipped => 'امپورٹ نہیں ہوئے';

  @override
  String get reportAccounts => 'نئے اکاؤنٹس';

  @override
  String get reportPeople => 'نئے لوگ';

  @override
  String get reportCategories => 'نئی کیٹیگریز';

  @override
  String skipBetweenPeople(int row) {
    return 'قطار $row: دو لوگوں کے درمیان منتقلی امپورٹ نہیں ہوئی';
  }

  @override
  String skipPersonAdjustment(int row) {
    return 'قطار $row: کسی شخص پر بغیر جوڑ کی منتقلی امپورٹ نہیں ہوئی';
  }

  @override
  String skipSameAccount(int row) {
    return 'قطار $row: ایک ہی اکاؤنٹ سے اسی اکاؤنٹ میں منتقلی امپورٹ نہیں ہوئی';
  }

  @override
  String get importNothingNew => 'اس فائل کا سب کچھ پہلے سے خرچہ میں ہے۔';

  @override
  String get importFailed =>
      'امپورٹ مکمل نہیں ہوا۔ کچھ تبدیل نہیں ہوا، دوبارہ کوشش کریں۔';

  @override
  String get backupNudgeTitle => 'اپنے ڈیٹا کا بیک اپ بنائیں';

  @override
  String get backupNudgeNever => 'آپ نے ابھی تک بیک اپ نہیں بنایا۔';

  @override
  String backupNudgeDays(int days) {
    return 'آخری بیک اپ $days دن پہلے۔';
  }

  @override
  String get integrityTitle => 'آپ کے ڈیٹا پر توجہ درکار ہے';

  @override
  String get integrityBody =>
      'حفاظتی جانچ میں خرابی ملی۔ احتیاطاً بیک اپ سے بحال کریں۔';

  @override
  String get monthStartLastWorking => 'آخری کاروباری دن';

  @override
  String get haptics => 'ہلکی وائبریشن';

  @override
  String get hapticsHint => 'انتخاب، محفوظ یا حذف کرنے پر ہلکا سا احساس';

  @override
  String get appLock => 'ایپ لاک';

  @override
  String get appLockHint => 'خرچہ کھولنے کے لیے پن، فنگر پرنٹ یا چہرہ';

  @override
  String get on => 'آن';

  @override
  String get off => 'آف';

  @override
  String get turnOnLock => 'ایپ لاک آن کریں';

  @override
  String get choosePin => '4 ہندسوں کا پن چنیں';

  @override
  String get confirmPin => 'دوبارہ درج کریں';

  @override
  String get pinMismatch => 'دونوں ایک جیسے نہیں تھے۔ دوبارہ کوشش کریں۔';

  @override
  String get enterPin => 'اپنا پن درج کریں';

  @override
  String get currentPin => 'اپنا موجودہ پن درج کریں';

  @override
  String get wrongPin => 'غلط پن';

  @override
  String pinPaused(String time) {
    return 'بہت زیادہ کوششیں۔ $time بعد دوبارہ کوشش کریں۔';
  }

  @override
  String get forgotPin => 'پن بھول گئے؟';

  @override
  String get forgotPinReason => 'خرچہ کا لاک بند کرنے کے لیے تصدیق کریں';

  @override
  String get lockTurnedOff =>
      'ایپ لاک بند ہے۔ نیا پن مزید → ایپ لاک میں رکھیں۔';

  @override
  String get unlockReason => 'خرچہ ان لاک کریں';

  @override
  String get useBiometrics => 'فنگر پرنٹ یا چہرہ';

  @override
  String get useBiometricsHint => 'پن لکھے بغیر کھولیں';

  @override
  String get changePin => 'پن تبدیل کریں';

  @override
  String get turnOffLock => 'ایپ لاک بند کریں';

  @override
  String get lockAfter => 'کب لاک ہو';

  @override
  String get lockAfterHint => 'خرچہ کتنی دیر پس منظر میں رہ سکتا ہے';

  @override
  String get lockImmediately => 'فوراً';

  @override
  String lockSeconds(int n) {
    return '$n سیکنڈ';
  }

  @override
  String lockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n منٹ',
      one: '1 منٹ',
    );
    return '$_temp0';
  }

  @override
  String get lockIsOn => 'ایپ لاک آن ہے';

  @override
  String get pinChanged => 'پن تبدیل ہو گیا';

  @override
  String get welcomeTitle => 'جانیں آپ کا پیسہ کہاں جاتا ہے';

  @override
  String get welcomeBody =>
      'چند سیکنڈ میں خرچ لکھیں۔ باقی حساب، بجٹ اور رپورٹس خرچہ سنبھالتا ہے۔';

  @override
  String get promiseOffline => 'آف لائن چلتا ہے۔ کبھی سائن اپ نہیں۔';

  @override
  String get promiseBackup => 'بیک اپ آپ کے فون یا آپ کی اپنی گوگل ڈرائیو میں';

  @override
  String get promisePayday => 'بجٹ جو آپ کی تنخواہ کی تاریخ کے ساتھ چلیں';

  @override
  String get promiseFree => 'مفت، اور کبھی کوئی اشتہار نہیں';

  @override
  String get setupTitle => 'اسے اپنا بنائیں';

  @override
  String get setupBody => 'یہ سب بعد میں مزید میں بدل سکتے ہیں۔';

  @override
  String get country => 'ملک';

  @override
  String get countryHint =>
      'اکاؤنٹ بناتے وقت آپ کے ملک کے بینک اور والیٹ دکھاتا ہے';

  @override
  String get countryOther => 'دیگر / بین الاقوامی';

  @override
  String get banksIn => 'بینک اور والیٹ:';

  @override
  String get mostUsedFirst => 'زیادہ استعمال والے پہلے';

  @override
  String get mostUsedFirstOn =>
      'سب سے زیادہ استعمال ہونے والے اکاؤنٹ پہلے، ہوم پر بھی';

  @override
  String get categoriesMostUsedOn =>
      'اندراج کرتے وقت سب سے زیادہ استعمال ہونے والی کیٹیگریز پہلے';

  @override
  String get mostUsedFirstOff => 'آپ کی اپنی ترتیب: ہینڈل گھسیٹ کر ترتیب دیں';

  @override
  String get yourOrder => 'اپنی ترتیب';

  @override
  String get toPay => 'ادا کرنا ہے';

  @override
  String get toPayEmptyTitle => 'کچھ ادا کرنا باقی نہیں';

  @override
  String get toPayEmptyBody =>
      'جو ابھی ادا کرنا ہے، جیسے صدقہ، کوئی بل یا وعدہ کی ہوئی رقم، یہاں لکھیں تاکہ بھول نہ جائیں۔';

  @override
  String get toPayAllDone => 'سب ادا ہو گیا۔ فہرست خالی ہے۔';

  @override
  String get addToPay => 'ادا کرنے کی چیز شامل کریں';

  @override
  String get editToPay => 'ادا کرنا ہے';

  @override
  String get toPayWhat => 'کس لیے';

  @override
  String get toPayWhatHint => 'صدقہ، اسکول فیس، علی کا تحفہ…';

  @override
  String get toPayWhatRequired => 'بتائیں کس لیے ہے';

  @override
  String get amountLabel => 'رقم';

  @override
  String get noDueDate => 'کوئی تاریخ نہیں';

  @override
  String get dueToday => 'آج ادا کرنا ہے';

  @override
  String dueOn(String date) {
    return 'ادائیگی $date';
  }

  @override
  String overdueSince(String date) {
    return '$date سے باقی';
  }

  @override
  String get categoryLater => 'زمرہ (اختیاری)';

  @override
  String get stillToPay => 'ابھی ادا کرنا ہے';

  @override
  String get pay => 'ادا کریں';

  @override
  String get paid => 'ادا شدہ';

  @override
  String paidOn(String date) {
    return '$date کو ادا کیا';
  }

  @override
  String get markPaidNoEntry => 'اندراج کے بغیر ادا شدہ کریں';

  @override
  String get toPayMarkedPaid => 'ادا شدہ کر دیا';

  @override
  String get markNotPaid => 'واپس فہرست میں';

  @override
  String get markNotPaidHint =>
      'اس کا اندراج رہے گا؛ ضرورت ہو تو الگ سے حذف کریں';

  @override
  String get deleteToPayTitle => 'اسے حذف کریں؟';

  @override
  String get deleteToPayBody =>
      'یہ آپ کی فہرست سے ہٹ جائے گا۔ اس کا پہلے سے بنا اندراج رہے گا۔';

  @override
  String get homeCurrency => 'کرنسی';

  @override
  String get homeCurrencyHint => 'کل رقم اور نئے اکاؤنٹس کے لیے';

  @override
  String get extrasTitle => 'کچھ اضافی چیزیں';

  @override
  String get extrasBody => 'دونوں اختیاری ہیں۔';

  @override
  String get extrasImport => 'حساب کتاب سے آ رہے ہیں؟';

  @override
  String get extrasImportHint => 'اپنا پرانا ریکارڈ ایک ساتھ لے آئیں';

  @override
  String get extrasLock => 'خرچہ کو پن سے لاک کریں';

  @override
  String get extrasLockHint => 'یا فنگر پرنٹ یا چہرے سے';

  @override
  String get howToUse => 'خرچہ کیسے استعمال کریں';

  @override
  String tourProgress(int step, int total) {
    return '$total میں سے $step';
  }

  @override
  String get tourAddTitle => 'اندراج شامل کریں';

  @override
  String get tourAddBody =>
      '+ دبائیں اور خرچ، آمدنی، اپنے اکاؤنٹس کے درمیان منتقلی، یا دیا اور واپس ملا ادھار لکھیں۔';

  @override
  String get tourSummaryTitle => 'آپ کا مہینہ ایک نظر میں';

  @override
  String get tourSummaryBody =>
      'آپ کے پاس کتنا ہے، اور اس مہینے کی آمد اور خرچ۔ کسی رقم پر ٹیپ کر کے تفصیل دیکھیں۔';

  @override
  String get tourEyeTitle => 'رقم چھپائیں یا دکھائیں';

  @override
  String get tourEyeBody =>
      'آنکھ والا بٹن دبا کر بیلنس دوسروں سے چھپائیں۔ ہمیشہ چھپا کر کھولنے کے لیے \"مزید\" میں \"بیلنس چھپائیں\" آن کریں۔';

  @override
  String get tourAccountsTitle => 'آپ کے اکاؤنٹس';

  @override
  String get tourAccountsBody =>
      'کیش، بینک اور والیٹ اپنے بیلنس کے ساتھ۔ نیا شامل کرنے یا بدلنے کے لیے \"اکاؤنٹس\" دبائیں۔';

  @override
  String get tourTransactionsBody =>
      'ایک وقت میں ایک مہینہ، نئے پہلے۔ تیر دوسرے مہینوں پر لے جاتے ہیں؛ چِپس سے چھانٹیں یا تلاش کریں۔ کسی اندراج کو دائیں کھینچ کر بدلیں، بائیں کھینچ کر حذف کریں۔';

  @override
  String get tourReportsBody =>
      'آپ کا پیسہ کہاں جاتا ہے، کسی بھی مہینے، سال یا تاریخوں کے چارٹ۔';

  @override
  String get tourMoreBody =>
      'بجٹ، لوگ (ادھار)، بیک اپ اور سیٹنگز۔ یہ تعارف یہاں سے کبھی بھی دوبارہ دیکھیں۔';

  @override
  String get skip => 'چھوڑیں';

  @override
  String get next => 'آگے';

  @override
  String get startUsing => 'خرچہ شروع کریں';

  @override
  String get categories => 'کیٹیگریز';

  @override
  String get addCategory => 'کیٹیگری شامل کریں';

  @override
  String get editCategory => 'کیٹیگری میں ترمیم';

  @override
  String get categoryName => 'نام';

  @override
  String get categoryIcon => 'آئیکن';

  @override
  String get categoryArchived => 'کیٹیگری آرکائیو ہو گئی';

  @override
  String duplicateCategoryName(String name) {
    return '$name نام کی کیٹیگری پہلے سے موجود ہے';
  }

  @override
  String get noCategories => 'یہاں ابھی کوئی کیٹیگری نہیں';

  @override
  String get about => 'تعارف';

  @override
  String version(String version) {
    return 'ورژن $version';
  }

  @override
  String get noAds =>
      'کبھی اشتہار نہیں۔ آپ کا ڈیٹا آپ کے فون پر رہتا ہے، جب تک آپ خود بیک اپ نہ کریں۔';

  @override
  String get logosNotice =>
      'بینکوں اور والیٹس کے لوگو ان کے مالکان کی ملکیت ہیں اور صرف آپ کے اکاؤنٹس آسانی سے ڈھونڈنے کے لیے دکھائے جاتے ہیں۔ خرچہ کا ان میں سے کسی سے کوئی تعلق نہیں۔ اگر آپ ان میں سے کسی کی نمائندگی کرتے ہیں اور اس کا لوگو ہٹوانا چاہتے ہیں تو ہم سے رابطہ کریں، ہم اسے ہٹا دیں گے۔';

  @override
  String get whatsNew => 'نیا کیا ہے';

  @override
  String get contactUs => 'ہم سے رابطہ';

  @override
  String get contactUsHint => 'ہمیں ای میل کریں، ساتھ ایک مختصر تکنیکی رپورٹ';

  @override
  String get copyDiagnostics => 'تشخیصی معلومات کاپی کریں';

  @override
  String get diagnosticsCopied =>
      'معلومات کاپی ہو گئیں۔ اپنے پیغام میں پیسٹ کریں۔';

  @override
  String get supportSubject => 'خرچہ سپورٹ';

  @override
  String get hideBalancesHint => 'ایپ ہمیشہ کل رقم اور بیلنس چھپا کر کھولیں';

  @override
  String get copyDiagnosticsHint =>
      'ایک مختصر تکنیکی رپورٹ، ہمیں پیغام میں پیسٹ کرنے کے لیے';

  @override
  String get noAccounts =>
      'ابھی کوئی اکاؤنٹ نہیں۔ لکھنا شروع کرنے کے لیے ایک شامل کریں۔';

  @override
  String get bioFaceId => 'فیس آئی ڈی';

  @override
  String get bioTouchId => 'ٹچ آئی ڈی';

  @override
  String get bioFace => 'چہرے سے ان لاک';

  @override
  String get bioFingerprint => 'فنگر پرنٹ';

  @override
  String offerBiometricTitle(String name) {
    return '$name سے ان لاک کریں؟';
  }

  @override
  String get offerBiometricBody =>
      'پن لکھنے سے تیز۔ آپ کا پن بھی کام کرتا رہے گا۔';

  @override
  String useBiometricNamed(String name) {
    return '$name استعمال کریں';
  }

  @override
  String get notNow => 'ابھی نہیں';

  @override
  String enableBiometricReason(String name) {
    return 'خرچہ کے لیے $name آن کرنے کی تصدیق کریں';
  }

  @override
  String get privacyPolicy => 'پرائیویسی پالیسی';

  @override
  String get privacyPolicyHint => 'خرچہ کیا محفوظ کرتا ہے اور کہاں';

  @override
  String get showBalancesReason => 'اپنے بیلنس دکھائیں';

  @override
  String get deleteEntryTitle => 'یہ اندراج حذف کریں؟';

  @override
  String get deleteEntryBody =>
      'یہ آپ کے بیلنس اور رپورٹس سے ہٹ جائے گا۔ فوراً بعد واپس لا سکتے ہیں۔';

  @override
  String get searchPeople => 'لوگ تلاش کریں';

  @override
  String get sortLargest => 'سب سے بڑی رقم پہلے';

  @override
  String get sortSmallest => 'سب سے چھوٹی رقم پہلے';

  @override
  String get sortName => 'نام کے حساب سے';

  @override
  String get sortBy => 'ترتیب';

  @override
  String get nobodyOwesYou => 'ابھی کسی نے آپ کو کچھ نہیں دینا۔';

  @override
  String get youOweNobody => 'ابھی آپ نے کسی کو کچھ نہیں دینا۔';

  @override
  String get noneSettled => 'ابھی کوئی حساب برابر نہیں ہوا۔';

  @override
  String noPeopleMatch(String query) {
    return '“$query” سے کوئی نہیں ملا';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لوگ',
      one: '1 شخص',
    );
    return '$_temp0';
  }

  @override
  String get split => 'تقسیم';

  @override
  String get splitWith => 'کس کے ساتھ تقسیم کریں';

  @override
  String splitTitle(String amount) {
    return '$amount تقسیم کریں';
  }

  @override
  String get splitHint =>
      'آپ کا حصہ خرچ کے طور پر محفوظ ہوگا، اور ہر شخص کا حصہ آپ کا دیا ہوا ادھار۔';

  @override
  String get splitYou => 'آپ';

  @override
  String get splitEqually => 'برابر تقسیم کریں';

  @override
  String splitLeft(String amount) {
    return 'ابھی $amount تقسیم کرنا باقی ہے';
  }

  @override
  String splitOver(String amount) {
    return 'بل سے $amount زیادہ';
  }

  @override
  String splitAddsUp(String amount) {
    return 'کُل $amount پورا';
  }

  @override
  String get saveSplit => 'تقسیم محفوظ کریں';

  @override
  String settleAmount(String amount) {
    return '$amount کا حساب برابر کریں';
  }

  @override
  String get theyPaidBack => 'انہوں نے واپس کر دیے';

  @override
  String get theyPaidBackHint => 'ملی ہوئی رقم درج کریں، اپنے کسی اکاؤنٹ میں';

  @override
  String get iPaidBack => 'میں نے واپس کر دیے';

  @override
  String get iPaidBackHint => 'دی ہوئی رقم درج کریں، اپنے کسی اکاؤنٹ سے';

  @override
  String get writeItOff => 'معاف کر دیں';

  @override
  String get writeItOffHint =>
      'یہ رقم واپس نہیں آئے گی۔ کسی اکاؤنٹ میں تبدیلی نہیں۔';

  @override
  String get theyLetItGo => 'انہوں نے معاف کر دیے';

  @override
  String get theyLetItGoHint =>
      'اب آپ نے یہ نہیں دینے۔ کسی اکاؤنٹ میں تبدیلی نہیں۔';

  @override
  String get writeOff => 'معاف کریں';

  @override
  String writeOffBody(String name) {
    return '$name یہ رقم واپس نہیں کریں گے۔';
  }

  @override
  String forgiveBody(String name) {
    return '$name نے یہ رقم معاف کر دی۔ اب آپ نے یہ نہیں دینی۔';
  }

  @override
  String get writeOffWhole => 'پوری رقم۔ کچھ حصے کے لیے کم کریں۔';

  @override
  String writeOffTooMuch(String amount) {
    return 'زیادہ سے زیادہ $amount';
  }

  @override
  String writeOffNoAccounts(String name) {
    return 'آپ کے اکاؤنٹس میں کوئی تبدیلی نہیں ہوگی۔ اس سے صرف $name کا حساب بند ہوگا، اور یہ خرچ میں شمار نہیں ہوگا۔';
  }

  @override
  String get forgiveNoAccounts =>
      'آپ کے اکاؤنٹس میں کوئی تبدیلی نہیں ہوگی۔ یہ آمدنی میں شمار نہیں ہوگا۔';

  @override
  String writeOffAction(String amount) {
    return '$amount معاف کریں';
  }

  @override
  String forgiveAction(String amount) {
    return '$amount معاف شدہ درج کریں';
  }

  @override
  String get writtenOff => 'معاف کیے';

  @override
  String get forgiven => 'انہوں نے معاف کیے';

  @override
  String get writeOffDeleted => 'معافی ہٹا دی گئی';

  @override
  String get forgivenToYou => 'آپ کو معاف ہوئے';

  @override
  String get updateTitle => 'خرچہ اپ ڈیٹ کریں';

  @override
  String get updateBody =>
      'یہ ورژن اب کام نہیں کرے گا۔ خرچہ استعمال کرتے رہنے کے لیے اپ ڈیٹ کریں؛ آپ کا سارا ریکارڈ آپ کے فون پر ہی رہے گا۔';

  @override
  String get updateNow => 'اپ ڈیٹ کریں';

  @override
  String get shareApp => 'خرچہ شیئر کریں';

  @override
  String get shareAppHint => 'کسی دوست کو بتائیں';

  @override
  String shareAppText(String link) {
    return 'میں اپنے خرچ کا حساب خرچہ میں رکھتا ہوں۔ یہ مفت ہے، انٹرنیٹ کے بغیر چلتی ہے اور اس میں اشتہار نہیں: $link';
  }

  @override
  String get rateApp => 'خرچہ کو ریٹ کریں';

  @override
  String get rateAppHint => 'گوگل پلے پر';

  @override
  String get moreApps => 'ہماری دوسری ایپس';

  @override
  String get ratingTitle => 'گوگل پلے پر خرچہ کو ریٹ کریں؟';

  @override
  String get ratingBody =>
      'آپ کی ریٹنگ سے دوسرے لوگ اسے ڈھونڈ پاتے ہیں۔ بس چند سیکنڈ لگیں گے۔';

  @override
  String get ratingRate => 'ریٹ کریں';

  @override
  String get ratingLater => 'ابھی نہیں';

  @override
  String get chooseMonth => 'مہینہ چنیں';

  @override
  String get moneyIn => 'آمد';

  @override
  String get moneyOut => 'خرچ';

  @override
  String get accountBalance => 'بیلنس';

  @override
  String get moneyInThisMonth => 'اس مہینے آیا';

  @override
  String budgetOf(String amount) {
    return 'بجٹ $amount';
  }

  @override
  String get noBudgetYet => 'اس مہینے کا بجٹ نہیں';

  @override
  String get noOverallBudget => 'کُل بجٹ نہیں';

  @override
  String leftThisMonth(String amount) {
    return 'اس مہینے $amount باقی';
  }

  @override
  String overThisMonth(String amount) {
    return 'اس مہینے $amount زیادہ';
  }

  @override
  String openedAt(String amount) {
    return 'مہینے کا آغاز $amount';
  }

  @override
  String get backToThisMonth => 'اس مہینے پر واپس';

  @override
  String toPayDue(String title, String date) {
    return '$title، $date تک';
  }

  @override
  String toPayWasDue(String title, String date) {
    return '$title، $date کو تھا';
  }

  @override
  String moreToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count اور',
      one: '+1 اور',
    );
    return '$_temp0';
  }

  @override
  String toPayTotal(String amount) {
    return '$amount ادا کرنا ہے';
  }

  @override
  String get sortNewest => 'نئے پہلے';

  @override
  String get sortOldest => 'پرانے پہلے';

  @override
  String get sortShortNewest => 'نئے';

  @override
  String get sortShortOldest => 'پرانے';

  @override
  String get sortShortLargest => 'بڑی رقم';

  @override
  String get sortShortSmallest => 'چھوٹی رقم';

  @override
  String get splitCategories => 'زمروں میں بانٹیں';

  @override
  String get addCategoryLine => 'زمرہ شامل کریں';

  @override
  String leftToAssign(String amount) {
    return '$amount ابھی باقی';
  }

  @override
  String overTotal(String amount) {
    return 'کُل سے $amount زیادہ';
  }

  @override
  String get problemSplit => 'حصوں کا جوڑ کُل رقم کے برابر ہونا چاہیے';

  @override
  String get toPersonLink => 'یہ اکاؤنٹ نہیں، ایک شخص ہے';

  @override
  String get toAccountLink => 'یہ شخص نہیں، ایک اکاؤنٹ ہے';

  @override
  String moveToPeople(String name) {
    return '$name کو لوگوں میں منتقل کریں';
  }

  @override
  String moveToAccounts(String name) {
    return '$name کو اکاؤنٹس میں منتقل کریں';
  }

  @override
  String moveToPeopleIntro(String name) {
    return '$name اکاؤنٹس سے نکل کر لوگوں میں شامل ہو گا۔ اس کے اندراجات اُدھار بن جائیں گے:';
  }

  @override
  String moveToPeopleJoins(String name) {
    return '$name اکاؤنٹس سے نکل کر لوگوں میں پہلے سے موجود $name کے ساتھ مل جائے گا۔ اس کے اندراجات اُدھار بن جائیں گے:';
  }

  @override
  String moveToAccountsIntro(String name) {
    return '$name لوگوں سے نکل کر اکاؤنٹ بن جائے گا۔ ان کے اُدھار ٹرانسفر بن جائیں گے:';
  }

  @override
  String convertTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹرانسفر',
      one: '1 ٹرانسفر',
    );
    return '$_temp0';
  }

  @override
  String convertLoansWith(String name) {
    return '$name کے ساتھ اُدھار';
  }

  @override
  String get convertStarting => 'ابتدائی بیلنس';

  @override
  String convertStartingOf(String name) {
    return '$name کا ابتدائی بیلنس';
  }

  @override
  String get convertStartingAccount => 'اکاؤنٹ کا ابتدائی بیلنس';

  @override
  String convertPaidByCount(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جو $name نے دیے',
      one: '1 جو $name نے دیا',
    );
    return '$_temp0';
  }

  @override
  String get convertBorrowedSpent => 'اُدھار لیا، پھر خرچ کیا';

  @override
  String convertCorrectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count درستگیاں',
      one: '1 درستگی',
    );
    return '$_temp0';
  }

  @override
  String get convertWriteOffs => 'معاف شدہ رقم';

  @override
  String convertLoansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اُدھار',
      one: '1 اُدھار',
    );
    return '$_temp0';
  }

  @override
  String convertTransfersWith(String name) {
    return '$name کے ساتھ ٹرانسفر';
  }

  @override
  String convertWriteOffsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاف شدہ',
      one: '1 معاف شدہ',
    );
    return '$_temp0';
  }

  @override
  String get convertCorrections => 'بیلنس کی درستگیاں';

  @override
  String convertThroughTitle(String name) {
    return 'جو $name نے آپ کے لیے دیا، وہ کس اکاؤنٹ میں درج ہو:';
  }

  @override
  String convertThroughHint(String account) {
    return '$account کا بیلنس نہیں بدلے گا: ہر رقم پہلے اُدھار آتی ہے، پھر خرچ ہوتی ہے۔';
  }

  @override
  String get convertAccountType => 'اکاؤنٹ کی قسم';

  @override
  String get convertAfter => 'بعد میں';

  @override
  String personOwesYou(String name, String amount) {
    return '$name نے آپ کے $amount دینے ہیں';
  }

  @override
  String youOwePerson(String name, String amount) {
    return 'آپ نے $name کے $amount دینے ہیں';
  }

  @override
  String personSettled(String name) {
    return '$name کا حساب برابر ہے';
  }

  @override
  String get convertBackupNote =>
      'پہلے اس فون پر بیک اپ محفوظ ہو گا۔ واپس کرنے کے لیے اسے بحال کریں۔';

  @override
  String convertBlockedRepeating(String name) {
    return 'دہرائے جانے والے اندراجات $name استعمال کرتے ہیں۔ پہلے انہیں بدلیں یا روکیں: مزید ← دہرائے جانے والے۔';
  }

  @override
  String convertBlockedCurrencies(String name) {
    return '$name کی رقمیں ایک سے زیادہ کرنسی میں ہیں، اس لیے یہ نہیں ہو سکتا۔';
  }

  @override
  String convertBlockedNoThrough(String currency, String name) {
    return '$name کی ادائیگیاں درج کرنے کے لیے کوئی اور $currency اکاؤنٹ نہیں۔ پہلے ایک بنائیں۔';
  }

  @override
  String convertBlockedName(String name) {
    return '$name نام کا اکاؤنٹ پہلے سے موجود ہے۔ پہلے کسی ایک کا نام بدلیں۔';
  }

  @override
  String convertDonePerson(String name) {
    return '$name اب لوگوں میں ہے';
  }

  @override
  String convertDoneAccount(String name) {
    return '$name اب ایک اکاؤنٹ ہے';
  }

  @override
  String get convertFailed => 'منتقل نہیں ہو سکا۔ کچھ نہیں بدلا۔';

  @override
  String get betweenPeople => 'لوگوں کے درمیان';

  @override
  String get transferChoose => 'اکاؤنٹ یا شخص';

  @override
  String transferOwesYou(String amount) {
    return 'آپ کو $amount دینے ہیں';
  }

  @override
  String transferYouOwe(String amount) {
    return 'آپ نے $amount دینے ہیں';
  }

  @override
  String transferLoanReceived(String person, String amount, String account) {
    return 'ادھار کے طور پر محفوظ: $person نے آپ کو $amount $account میں دیے';
  }

  @override
  String transferLoanGiven(String person, String amount, String account) {
    return 'ادھار کے طور پر محفوظ: آپ نے $person کو $amount $account سے دیے';
  }

  @override
  String get swap => 'بدلیں';

  @override
  String get recordedThrough => 'کس اکاؤنٹ میں درج';

  @override
  String throughUnchanged(String account) {
    return '$account میں درج؛ اس کا بیلنس نہیں بدلتا۔';
  }

  @override
  String paidForYou(String from, String to) {
    return '$from نے آپ کی طرف سے $to کو دیے';
  }

  @override
  String paidForYouAmount(String from, String to, String amount) {
    return '$from نے آپ کی طرف سے $to کو $amount دیے';
  }

  @override
  String owesYouAmount(String amount) {
    return 'آپ کے $amount دینے ہیں';
  }

  @override
  String youOweAmount(String amount) {
    return 'آپ نے $amount دینے ہیں';
  }

  @override
  String get problemSamePerson => 'دو مختلف لوگ چنیں';

  @override
  String paidForMe(String name) {
    return 'میری طرف سے $name کو دیے';
  }

  @override
  String paidByForMe(String name) {
    return '$name نے میری طرف سے دیے';
  }

  @override
  String deletePeopleTransferBody(String from, String to) {
    return 'دونوں طرف مٹ جائیں گے: $from کا $to کو دینا۔';
  }

  @override
  String splitPart(int index, int count) {
    return '$count میں سے $index';
  }

  @override
  String splitAcross(int count) {
    return '$count زمروں میں بٹا ہوا';
  }

  @override
  String get deleteSplitTitle => 'پورا بٹوارہ حذف کریں؟';

  @override
  String deleteSplitBody(int count) {
    return 'اس اندراج کے تمام $count حصے حذف ہو جائیں گے۔ آپ اسے واپس لا سکتے ہیں۔';
  }

  @override
  String get splitIncomplete => 'ہر لائن کا زمرہ اور رقم چاہیے';

  @override
  String get updateAvailableTitle => 'نیا ورژن تیار ہے';

  @override
  String get updateAvailableBody =>
      'تازہ ترین بہتریوں کے لیے خرچہ اپ ڈیٹ کریں۔ آپ ایپ استعمال کرتے رہیں، یہ ساتھ ساتھ ڈاؤن لوڈ ہو جائے گا۔';

  @override
  String get updateDownloaded => 'اپ ڈیٹ ڈاؤن لوڈ ہو گئی';

  @override
  String get restart => 'دوبارہ شروع کریں';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get languageBengali => 'বাংলা';

  @override
  String get shareReport => 'رپورٹ شیئر کریں';

  @override
  String shareReportHint(String name) {
    return '$name کے ساتھ آپ کے حساب کی PDF';
  }

  @override
  String get reportPeriod => 'مدت';

  @override
  String get reportThisWeek => 'یہ ہفتہ';

  @override
  String get reportThisMonth => 'یہ مہینہ';

  @override
  String get reportLastMonth => 'پچھلا مہینہ';

  @override
  String get reportLast3Months => 'پچھلے 3 مہینے';

  @override
  String get reportThisYear => 'یہ سال';

  @override
  String get reportFrom => 'سے';

  @override
  String get reportTo => 'تک';

  @override
  String get reportYourName => 'رپورٹ پر آپ کا نام (اختیاری)';

  @override
  String reportEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اندراجات',
      one: '1 اندراج',
      zero: 'کوئی اندراج نہیں',
    );
    return '$_temp0';
  }

  @override
  String get sharePdf => 'PDF شیئر کریں';

  @override
  String get pdfStatement => 'حساب کا گوشوارہ';

  @override
  String pdfMadeOn(String date) {
    return '$date کو بنایا گیا';
  }

  @override
  String pdfBetween(String me, String name) {
    return '$me اور $name کے درمیان';
  }

  @override
  String get pdfBroughtForward => 'پچھلا بقایا';

  @override
  String pdfGivenTo(String name) {
    return '$name کو دیے';
  }

  @override
  String pdfReceivedFrom(String name) {
    return '$name سے ملے';
  }

  @override
  String get pdfDetails => 'تفصیل';

  @override
  String get pdfGiven => 'دیے';

  @override
  String get pdfReceived => 'ملے';

  @override
  String get pdfBalance => 'بقایا';

  @override
  String pdfOwesYou(String name) {
    return '$name نے آپ کے دینے ہیں';
  }

  @override
  String pdfOwesMe(String name, String me) {
    return '$name نے $me کے دینے ہیں';
  }

  @override
  String pdfYouOwe(String name) {
    return 'آپ نے $name کے دینے ہیں';
  }

  @override
  String pdfMeOwes(String me, String name) {
    return '$me نے $name کے دینے ہیں';
  }

  @override
  String get pdfMadeWith => 'خرچہ ایپ سے بنی';

  @override
  String get pdfPitch => 'خرچ اور ادھار کی مفت ایپ۔ Google Play سے حاصل کریں۔';

  @override
  String get pdfScan => 'خرچہ حاصل کرنے کے لیے اسکین کریں';

  @override
  String pdfPage(int page, int total) {
    return 'صفحہ $page از $total';
  }

  @override
  String shareAccountHint(String name) {
    return '$name کے حساب کی PDF';
  }

  @override
  String get pdfAccountStatement => 'اکاؤنٹ کا گوشوارہ';

  @override
  String get pdfMoneyIn => 'آمد';

  @override
  String get pdfMoneyOut => 'خرچ';

  @override
  String get closingBalance => 'اختتامی بیلنس';

  @override
  String reportBalance(String amount) {
    return 'بیلنس $amount';
  }

  @override
  String get sendFeedback => 'رائے بھیجیں';

  @override
  String get sendFeedbackHint => 'تجاویز، مسائل، فرمائشیں';

  @override
  String get feedbackIntro => 'تجاویز، مسائل، کچھ بھی۔ ہم ہر پیغام پڑھتے ہیں۔';

  @override
  String get feedbackIdea => 'تجویز';

  @override
  String get feedbackProblem => 'مسئلہ';

  @override
  String get feedbackMessageHint => 'خرچہ کو کیا چیز بہتر بنائے گی؟';

  @override
  String get feedbackContact => 'ای میل یا واٹس ایپ، اگر جواب چاہیے (اختیاری)';

  @override
  String get feedbackWhatsSent =>
      'ایپ ورژن اور فون کے سسٹم ورژن کے ساتھ بھیجا جاتا ہے، اور کچھ نہیں۔';

  @override
  String get feedbackSend => 'بھیجیں';

  @override
  String get feedbackEmail => 'اس کے بجائے ای میل کریں';

  @override
  String get feedbackThanks =>
      'شکریہ! ہمارا جواب مزید ← آپ کے پیغامات میں نظر آئے گا۔';

  @override
  String get feedbackQueued => 'محفوظ ہو گیا۔ انٹرنیٹ آنے پر بھیج دیا جائے گا۔';

  @override
  String get feedbackFailed =>
      'نہیں بھیجا جا سکا۔ دوبارہ کوشش کریں یا ای میل کریں۔';

  @override
  String get feedbackTooMany =>
      'آپ پہلے ہی کچھ پیغامات بھیج چکے ہیں۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get feedbackDuplicate => 'آپ یہ پیغام پہلے ہی بھیج چکے ہیں۔';

  @override
  String get yourMessages => 'آپ کے پیغامات';

  @override
  String get yourMessagesHint => 'خرچہ ٹیم کے جوابات';

  @override
  String get yourMessagesNew => 'ٹیم نے جواب دیا';

  @override
  String get kharchaTeam => 'خرچہ ٹیم';

  @override
  String get teamReplied => 'خرچہ ٹیم نے جواب دیا';

  @override
  String get messageUpdated => 'آپ کے پیغام پر نئی اطلاع ہے';

  @override
  String get openMessages => 'کھولیں';

  @override
  String get messageYou => 'آپ';

  @override
  String get stepSent => 'بھیجا گیا';

  @override
  String get stepSeen => 'دیکھا گیا';

  @override
  String get stepReplied => 'جواب دیا';

  @override
  String get stepFixed => 'ٹھیک ہو گیا';

  @override
  String get stepAdded => 'شامل ہو گیا';

  @override
  String get stepDone => 'مکمل';

  @override
  String get stepClosed => 'بند';

  @override
  String get replyAction => 'جواب دیں';

  @override
  String get replyHint => 'جواب لکھیں…';

  @override
  String get replyFull =>
      'یہ گفتگو بھر چکی ہے۔ رائے بھیجیں سے نیا پیغام بھیجیں۔';

  @override
  String get replyTooSoon => 'دوبارہ جواب دینے سے پہلے چند سیکنڈ انتظار کریں۔';

  @override
  String get replyRefused => 'آپ کا جواب نہیں بھیجا جا سکا۔';

  @override
  String get noMessages => 'ابھی کوئی پیغام نہیں';

  @override
  String get noMessagesBody =>
      'مزید ← رائے بھیجیں سے ہمیں کوئی تجویز یا مسئلہ بھیجیں، ہمارے جوابات یہاں نظر آئیں گے۔';

  @override
  String feedbackSubject(String kind) {
    return 'Kharcha feedback: $kind';
  }

  @override
  String get sendFileTitle => 'یہ فائل ہمیں بھیجیں';

  @override
  String get sendFileBody =>
      'تاکہ ہم دیکھ سکیں یہ امپورٹ کیوں نہیں ہوئی اور اسے ٹھیک کریں۔ فیصلہ آپ کا ہے؛ بھیجیں دبانے تک کچھ نہیں جاتا۔';

  @override
  String get sendFileAction => 'بھیجیں';

  @override
  String get sendFileConfirmTitle => 'یہ فائل خرچہ ٹیم کو بھیجیں؟';

  @override
  String get sendFileConfirmBody =>
      'اس فائل میں آپ کے اندراجات ہیں: نام، رقم اور نوٹس۔ اسے صرف خرچہ ٹیم کھول سکتی ہے۔ ہم اسے صرف یہ امپورٹ ٹھیک کرنے کے لیے استعمال کریں گے، اور ٹھیک ہونے پر مٹا دیں گے۔ پہلے مٹوانے کے لیے رائے بھیجیں سے ہمیں لکھیں۔';

  @override
  String get sendFileConfirm => 'فائل بھیجیں';

  @override
  String get sendFileSending => 'بھیجی جا رہی ہے…';

  @override
  String get sendFileSent =>
      'بھیج دی گئی۔ شکریہ، ہم اسے دیکھ کر اپڈیٹ میں ٹھیک کریں گے۔';

  @override
  String get sendFileQueued => 'آپ کے آن لائن ہونے پر بھیج دی جائے گی۔';

  @override
  String get sendFileTooLarge =>
      'یہ فائل یہاں سے بھیجنے کے لیے بہت بڑی ہے (4 MB سے زیادہ)۔ اسے ای میل کر دیں۔';

  @override
  String get sendFileFailed =>
      'بھیجی نہیں جا سکی۔ انٹرنیٹ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get importKharchaBackup =>
      'یہ خرچہ کا بیک اپ ہے۔ بیک اپ امپورٹ نہیں، ریسٹور ہوتا ہے: ریسٹور کرنے سے ایپ میں موجود سب کچھ بیک اپ سے بدل جاتا ہے۔';

  @override
  String get restoreThisBackup => 'یہ بیک اپ ریسٹور کریں';

  @override
  String get logo => 'لوگو';

  @override
  String get logoFromName => 'نام سے';

  @override
  String logoFromNameFound(String bank) {
    return '$bank · نام سے';
  }

  @override
  String get logoNoneFound => 'نام میں کوئی بینک نہیں: خود چنیں';

  @override
  String get logoNone => 'کوئی لوگو نہیں';

  @override
  String get logoPhoto => 'آپ کی تصویر';

  @override
  String get logoChoosePhoto => 'تصاویر سے چنیں';

  @override
  String get logoOtherCountries => 'دوسرے ممالک';

  @override
  String get logoPhotoFailed =>
      'یہ تصویر استعمال نہیں ہو سکی۔ کوئی اور آزمائیں۔';

  @override
  String get warranties => 'وارنٹیاں';

  @override
  String get warranty => 'وارنٹی';

  @override
  String get warrantyNone => 'کوئی نہیں';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ماہ',
      one: '1 ماہ',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سال',
      one: '1 سال',
    );
    return '$_temp0';
  }

  @override
  String get warrantyPickEnd => 'آخری تاریخ چنیں';

  @override
  String get warrantyItem => 'چیز';

  @override
  String get warrantyItemHint => 'فریج، فون، اے سی…';

  @override
  String get warrantyItemRequired => 'چیز کا نام لکھیں';

  @override
  String warrantyEndsRemind(String date) {
    return '$date کو ختم · ہم 30 اور 7 دن پہلے یاد دلائیں گے';
  }

  @override
  String warrantyEnds(String date) {
    return '$date کو ختم';
  }

  @override
  String warrantyEndedOn(String date) {
    return '$date کو ختم ہو گئی';
  }

  @override
  String get warrantyEnded => 'ختم';

  @override
  String get warrantyEndsToday => 'آج ختم';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن باقی',
      one: '1 دن باقی',
    );
    return '$_temp0';
  }

  @override
  String get warrantyEndingSoon => 'جلد ختم ہونے والی';

  @override
  String get warrantyActive => 'جاری';

  @override
  String warrantyUntil(String date) {
    return '$date تک';
  }

  @override
  String get addWarranty => 'وارنٹی شامل کریں';

  @override
  String get editWarranty => 'وارنٹی میں ترمیم';

  @override
  String get warrantyShop => 'دکان';

  @override
  String get warrantyShopHint => 'کہاں سے خریدی (اختیاری)';

  @override
  String get warrantyBoughtOn => 'خریداری کی تاریخ';

  @override
  String get warrantyLength => 'وارنٹی کی مدت';

  @override
  String get warrantyPrice => 'قیمت (اختیاری)';

  @override
  String get warrantyPhotos => 'تصاویر';

  @override
  String get warrantyPhotosHint => 'رسید اور وارنٹی کارڈ';

  @override
  String get addPhoto => 'تصویر شامل کریں';

  @override
  String get warrantiesEmptyTitle => 'ابھی کوئی وارنٹی نہیں';

  @override
  String get warrantiesEmptyBody =>
      'ہر وارنٹی کی آخری تاریخ اور رسید یہاں رکھیں، ختم ہونے سے پہلے ہم یاد دلائیں گے۔ کسی خرچ میں بھی \"مزید شامل کریں\" سے وارنٹی شامل کر سکتے ہیں۔';

  @override
  String get deleteWarrantyTitle => 'یہ وارنٹی حذف کریں؟';

  @override
  String get deleteWarrantyBody => 'اس کی تصاویر بھی حذف ہو جائیں گی۔';

  @override
  String get deleteLinkedWarrantyBody => 'خرچ اور اس کی رسیدیں باقی رہیں گی۔';

  @override
  String get warrantyDeleted => 'وارنٹی حذف ہو گئی';

  @override
  String warrantyReminderTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'وارنٹی $days دن میں ختم ہو رہی ہے',
      one: 'وارنٹی کل ختم ہو رہی ہے',
    );
    return '$_temp0';
  }

  @override
  String warrantyReminderBody(String item, String date) {
    return '$item · $date کو ختم';
  }

  @override
  String warrantyEndingCount(int count) {
    return '$count جلد ختم';
  }

  @override
  String get warrantyFromExpenseHint => 'تصاویر خرچ کی رسیدوں سے آتی ہیں۔';

  @override
  String get arrangeHome => 'ہوم ترتیب دیں';

  @override
  String get arrangeHomeHint => 'حصے کو ہینڈل سے کھینچیں، یا چھپا دیں';

  @override
  String get homeHide => 'چھپائیں';

  @override
  String homeMove(String section) {
    return '$section منتقل کریں';
  }

  @override
  String get addToHome => 'ہوم پر لائیں';

  @override
  String get homeAllShown => 'سب کچھ ہوم پر ہے۔';

  @override
  String get homeReset => 'پہلے جیسا';

  @override
  String get homeSectionSummary => 'نیٹ ورتھ کارڈ';

  @override
  String get homeSectionQuickActions => 'فوری بٹن';

  @override
  String get spendingByCategory => 'کیٹیگری کے حساب سے خرچ';

  @override
  String get warrantiesEndingSoon => 'جلد ختم ہونے والی وارنٹیاں';

  @override
  String get homeAboutSummary => 'نیٹ ورتھ، آمدنی اور خرچ، بجٹ';

  @override
  String get homeAboutQuickActions => 'اندراج جلدی شامل کرنے کے بٹن';

  @override
  String get homeAboutAccounts => 'ہر اکاؤنٹ اور اس کا بیلنس';

  @override
  String get homeAboutAttention => 'حد کے قریب بجٹ، ادائیگیاں، ادھار';

  @override
  String get homeAboutRecent => 'آپ کے تازہ اندراج';

  @override
  String get homeAboutSpending => 'مہینے کا خرچ، سب سے بڑا پہلے';

  @override
  String get homeAboutPeople => 'کس نے آپ کو دینا ہے، آپ نے کس کو دینا ہے';

  @override
  String homeAboutWarranties(int days) {
    return '$days دن میں ختم ہونے والی';
  }

  @override
  String get homeAboutToPay => 'جو ابھی ادا کرنا ہے، پہلے والا اوپر';

  @override
  String get homeAboutRecurring => 'اگلی دہرائی جانے والی ادائیگیاں';

  @override
  String get homeAboutBudgets => 'اس مہینے ہر کیٹیگری کا بجٹ';

  @override
  String get homeSectionEmpty => 'ابھی یہاں کچھ نہیں';

  @override
  String get quickActionsChoose => 'منتخب کریں';

  @override
  String quickActionsAtLeast(int count) {
    return 'کم از کم $count رکھیں';
  }

  @override
  String get homeMoveHandle => 'منتقل کریں';

  @override
  String get arrangeIntroTitle => 'نیا: ہوم اپنی مرضی سے ترتیب دیں';

  @override
  String get arrangeIntroBody =>
      'ہوم ترتیب دیں پر ٹیپ کریں، یا کسی حصے کو دبائے رکھیں: حصے آگے پیچھے کریں، چھپائیں، اور خرچ، لوگ اور وارنٹیاں جیسے نئے حصے شامل کریں۔';

  @override
  String get tryIt => 'آزمائیں';

  @override
  String get duplicate => 'نقل بنائیں';

  @override
  String get duplicateEllipsis => 'نقل بنائیں…';

  @override
  String get duplicateHint =>
      'ایک نقل کھلتی ہے، تاکہ پہلے تاریخ یا کچھ اور بدل سکیں';

  @override
  String duplicateNote(String date) {
    return '$date والے اندراج کی نقل';
  }

  @override
  String get addAgainToday => 'آج دوبارہ شامل کریں';

  @override
  String get addAgainTodayHint =>
      'آج کی تاریخ سے نقل محفوظ ہو جاتی ہے، واپس بھی لے سکتے ہیں';

  @override
  String get addedAgain => 'آج کے لیے دوبارہ شامل ہو گیا';

  @override
  String get compactLists => 'مختصر فہرستیں';

  @override
  String get compactListsHint =>
      'چھوٹی قطاریں، تاکہ اسکرین پر زیادہ اندراجات آئیں';

  @override
  String get homeCard => 'ہوم کارڈ';

  @override
  String get homeCardGreen => 'سبز';

  @override
  String get homeCardDeep => 'گہرا سبز';

  @override
  String addToAccount(String account) {
    return '$account میں شامل کریں';
  }

  @override
  String get addHere => 'یہاں شامل کریں';

  @override
  String get calculator => 'کیلکولیٹر';

  @override
  String calculatorUse(String amount) {
    return '$amount استعمال کریں';
  }

  @override
  String get currencyCommon => 'عام';

  @override
  String get currencyAll => 'تمام کرنسیاں';

  @override
  String get fileNotOpened =>
      'یہ فائل نہیں کھل سکی۔ اگر یہ Google Drive یا کسی اور ایپ میں ہے تو پہلے اسے فون میں ڈاؤن لوڈ کریں، پھر دوبارہ منتخب کریں۔';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'खर्चा';

  @override
  String get greetingMorning => 'शुभ प्रभात';

  @override
  String get greetingAfternoon => 'शुभ दिउँसो';

  @override
  String get greetingEvening => 'शुभ साँझ';

  @override
  String get navHome => 'होम';

  @override
  String get navTransactions => 'कारोबार';

  @override
  String get navAdd => 'नयाँ';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get navMore => 'थप';

  @override
  String get addTransactionTitle => 'कारोबार थप्नुहोस्';

  @override
  String get comingSoon => 'छिट्टै आउँदैछ';

  @override
  String get settingsTheme => 'थिम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get homeEmpty =>
      'एक नजरमा तपाईंको महिना: ब्यालेन्स, बजेट र हालको खर्च।';

  @override
  String get transactionsEmpty => 'हरेक खर्च, आम्दानी र ट्रान्सफर, दिनअनुसार।';

  @override
  String get reportsEmpty => 'जुनसुकै मितिको चार्ट, पूरा इतिहाससहित।';

  @override
  String get addEmpty => 'तीन ट्यापमा खर्च लेख्नुहोस्।';

  @override
  String get settingsAppearance => 'रूपरङ';

  @override
  String get settingsTitle => 'सेटिङ';

  @override
  String get settingsHint => 'रिमाइन्डर, मुद्रा, गोपनीयता, थिम, भाषा';

  @override
  String get settingsMoney => 'पैसा';

  @override
  String get settingsPrivacy => 'गोपनीयता';

  @override
  String get backupAndData => 'ब्याकअप र डाटा';

  @override
  String get yourData => 'तपाईंको डाटा';

  @override
  String backedUpDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिनअघि ब्याकअप भयो',
      one: 'हिजो ब्याकअप भयो',
      zero: 'आज ब्याकअप भयो',
    );
    return '$_temp0';
  }

  @override
  String budgetUsed(int pct) {
    return '$pct% प्रयोग भयो';
  }

  @override
  String get budgetUsedShort => 'प्रयोग';

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बजेट',
      one: '1 बजेट',
    );
    return '$_temp0';
  }

  @override
  String get typeExpense => 'खर्च';

  @override
  String get typeIncome => 'आम्दानी';

  @override
  String get typeTransfer => 'ट्रान्सफर';

  @override
  String get actionLoan => 'उधारो';

  @override
  String get actionInvest => 'लगानी';

  @override
  String get save => 'सेभ गर्नुहोस्';

  @override
  String get done => 'भयो';

  @override
  String get clear => 'खाली गर्नुहोस्';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get undo => 'फिर्ता गर्नुहोस्';

  @override
  String get edit => 'सम्पादन';

  @override
  String get delete => 'मेटाउनुहोस्';

  @override
  String get saved => 'सेभ भयो';

  @override
  String get deleted => 'कारोबार मेटियो';

  @override
  String get noCategory => 'श्रेणी छैन';

  @override
  String get category => 'श्रेणी';

  @override
  String get account => 'खाता';

  @override
  String get fromAccount => 'कहाँबाट';

  @override
  String get toAccount => 'कहाँ';

  @override
  String get paidFrom => 'कुन खाताबाट';

  @override
  String get receivedIn => 'कुन खातामा';

  @override
  String get whenLabel => 'कहिले';

  @override
  String get otherDay => 'अन्य';

  @override
  String get pickDay => 'दिन छान्नुहोस्';

  @override
  String get addMore => 'अरू थप्नुहोस्';

  @override
  String get date => 'मिति';

  @override
  String get note => 'नोट';

  @override
  String get notePlaceholder => 'नोट लेख्नुहोस्';

  @override
  String get tags => 'ट्याग';

  @override
  String get tagsHint => 'अल्पविरामले छुट्याउनुहोस्, जस्तै अफिस, खाजा';

  @override
  String get receipts => 'रसिद';

  @override
  String get addReceipt => 'रसिद थप्नुहोस्';

  @override
  String get takePhoto => 'फोटो खिच्नुहोस्';

  @override
  String get chooseFromGallery => 'ग्यालरीबाट छान्नुहोस्';

  @override
  String get receives => 'प्राप्त';

  @override
  String rateLabel(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'हिजो';

  @override
  String get problemAmount => 'रकम लेख्नुहोस्';

  @override
  String get problemAccount => 'खाता छान्नुहोस्';

  @override
  String get problemDestination => 'पैसा कहाँ जाने, छान्नुहोस्';

  @override
  String get problemSameAccount => 'दुई फरक खाता छान्नुहोस्';

  @override
  String get problemConversion => 'प्राप्त रकम लेख्नुहोस्';

  @override
  String get receiptFailed =>
      'त्यो फोटो जोड्न सकिएन। अर्को फोटो प्रयास गर्नुहोस्।';

  @override
  String get search => 'खोज्नुहोस्';

  @override
  String get searchHint => 'नोट, रकम, श्रेणी वा ट्याग';

  @override
  String get filterType => 'प्रकार';

  @override
  String get filter => 'फिल्टर';

  @override
  String get clearFilters => 'फिल्टर हटाउनुहोस्';

  @override
  String get kindAll => 'सबै';

  @override
  String get kindExpenses => 'खर्च';

  @override
  String get kindTransfers => 'ट्रान्सफर';

  @override
  String get noEntriesThisMonth => 'यो महिना केही छैन';

  @override
  String get noEntriesThisMonthBody =>
      'यो महिनाका लागि थपेका इन्ट्री यहाँ देखिन्छन्।';

  @override
  String get showPeriod => 'देखाउनुहोस्';

  @override
  String get pickMonth => 'महिना छान्नुहोस्…';

  @override
  String get filterAccount => 'खाता';

  @override
  String get filterCategory => 'श्रेणी';

  @override
  String get filterTag => 'ट्याग';

  @override
  String get noTransactions => 'अहिलेसम्म कुनै कारोबार छैन';

  @override
  String get noTransactionsBody => 'पहिलो खर्च लेख्न + थिच्नुहोस्।';

  @override
  String get noMatches => 'केही भेटिएन';

  @override
  String get noMatchesBody =>
      'अर्को खोज प्रयास गर्नुहोस् वा फिल्टर हटाउनुहोस्।';

  @override
  String get addTransaction => 'कारोबार थप्नुहोस्';

  @override
  String get editTransaction => 'कारोबार सम्पादन';

  @override
  String get transferTitle => 'ट्रान्सफर';

  @override
  String get exchangeRate => 'विनिमय दर';

  @override
  String get accounts => 'खाताहरू';

  @override
  String get addAccount => 'खाता थप्नुहोस्';

  @override
  String get accountsAsGrid => 'ग्रिडमा देखाउनुहोस्';

  @override
  String get accountsAsRow => 'एक पङ्क्तिमा देखाउनुहोस्';

  @override
  String get newAccount => 'नयाँ खाता';

  @override
  String get editAccount => 'खाता सम्पादन';

  @override
  String get accountName => 'नाम';

  @override
  String get accountType => 'प्रकार';

  @override
  String get currency => 'मुद्रा';

  @override
  String get openingBalance => 'सुरुको ब्यालेन्स';

  @override
  String get excludeFromTotal => 'कुल सम्पत्तिमा नगन्नुहोस्';

  @override
  String get excludeFromTotalHint => 'बचत वा खर्च नगर्ने पैसाका लागि';

  @override
  String get archive => 'आर्काइभ गर्नुहोस्';

  @override
  String get archived => 'आर्काइभ गरिएको';

  @override
  String get restore => 'रिस्टोर गर्नुहोस्';

  @override
  String get netWorth => 'कुल सम्पत्ति';

  @override
  String get netWorthLoans => 'उधारो समावेश गर्नुहोस्';

  @override
  String get netWorthLoansHint =>
      'मानिसहरूले तपाईंलाई दिनुपर्ने, तपाईंले तिर्नुपर्ने घटाएर';

  @override
  String get custom => 'आफ्नै';

  @override
  String get customHint => 'अरू कुनै बैंक, वालेट वा नगद';

  @override
  String duplicateAccountName(String name) {
    return '$name नामको खाता पहिल्यै छ';
  }

  @override
  String get nameRequired => 'नाम लेख्नुहोस्';

  @override
  String get invalidAmount => 'सही रकम लेख्नुहोस्';

  @override
  String get notInTotal => 'कुलमा छैन';

  @override
  String get accountTypeCash => 'नगद';

  @override
  String get accountTypeBank => 'बैंक';

  @override
  String get accountTypeWallet => 'वालेट';

  @override
  String get accountTypeCard => 'कार्ड';

  @override
  String get accountTypeSavings => 'बचत';

  @override
  String get chooseAccount => 'खाता छान्नुहोस्';

  @override
  String get chooseCategory => 'श्रेणी छान्नुहोस्';

  @override
  String get thisCycle => 'यो महिना';

  @override
  String get income => 'आम्दानी';

  @override
  String get spent => 'खर्च';

  @override
  String get spentThisMonth => 'यो महिनाको खर्च';

  @override
  String spentIn(String period) {
    return 'खर्च · $period';
  }

  @override
  String get gotIt => 'बुझेँ';

  @override
  String get recent => 'हालैका';

  @override
  String get needsAttention => 'ध्यान दिनुपर्ने';

  @override
  String overdueCount(int count) {
    return '$count को म्याद नाघ्यो';
  }

  @override
  String get seeAll => 'सबै हेर्नुहोस्';

  @override
  String get hideBalances => 'ब्यालेन्स लुकाउनुहोस्';

  @override
  String get showBalances => 'ब्यालेन्स देखाउनुहोस्';

  @override
  String get yourMoney => 'तपाईंको पैसा';

  @override
  String get accountArchived => 'खाता आर्काइभ भयो';

  @override
  String get saveExpense => 'खर्च सेभ गर्नुहोस्';

  @override
  String get saveIncome => 'आम्दानी सेभ गर्नुहोस्';

  @override
  String get saveTransfer => 'ट्रान्सफर सेभ गर्नुहोस्';

  @override
  String get allCategories => 'सबै';

  @override
  String tagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ट्याग',
      one: '1 ट्याग',
    );
    return '$_temp0';
  }

  @override
  String receiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रसिद',
      one: '1 रसिद',
    );
    return '$_temp0';
  }

  @override
  String get receipt => 'रसिद';

  @override
  String get budgets => 'बजेट';

  @override
  String get overallBudget => 'समग्र';

  @override
  String get overallBudgetHint => 'यो महिनाको सबै खर्च';

  @override
  String get addBudget => 'बजेट थप्नुहोस्';

  @override
  String get setBudget => 'बजेट तोक्नुहोस्';

  @override
  String get editBudget => 'बजेट सम्पादन';

  @override
  String get removeBudget => 'बजेट हटाउनुहोस्';

  @override
  String get copyLastMonth => 'गत महिनाबाट कपी गर्नुहोस्';

  @override
  String copiedBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बजेट कपी भए',
      one: '1 बजेट कपी भयो',
      zero: 'गत महिना कपी गर्ने बजेट थिएन',
    );
    return '$_temp0';
  }

  @override
  String get noBudgets => 'अहिलेसम्म कुनै बजेट छैन';

  @override
  String get noBudgetsBody =>
      'महिना वा कुनै श्रेणीको सीमा तोक्नुहोस्, र खर्च गर्दै जाँदा त्यो भरिँदै गएको हेर्नुहोस्।';

  @override
  String budgetLeft(String amount) {
    return '$amount बाँकी';
  }

  @override
  String budgetOver(String amount) {
    return '$amount बढी';
  }

  @override
  String get budgetLimit => 'मासिक सीमा';

  @override
  String get previousCycle => 'अघिल्लो महिना';

  @override
  String get nextCycle => 'अर्को महिना';

  @override
  String get people => 'मानिसहरू';

  @override
  String get youllReceive => 'तपाईंले पाउनुपर्ने';

  @override
  String get youOwe => 'तपाईंले तिर्नुपर्ने';

  @override
  String get addPerson => 'व्यक्ति थप्नुहोस्';

  @override
  String get personName => 'नाम';

  @override
  String get person => 'व्यक्ति';

  @override
  String get choosePerson => 'व्यक्ति छान्नुहोस्';

  @override
  String get noPeople => 'अहिलेसम्म कुनै उधारो छैन';

  @override
  String get noPeopleBody =>
      'जसलाई उधारो दिनुहुन्छ वा जसबाट लिनुहुन्छ, उहाँलाई थप्नुहोस्।';

  @override
  String get owesYou => 'तपाईंलाई दिनुपर्ने';

  @override
  String get youOweThem => 'तपाईंले दिनुपर्ने';

  @override
  String get startingBalance => 'सुरुको ब्यालेन्स';

  @override
  String get startingBalanceOptional => 'सुरुको ब्यालेन्स (ऐच्छिक)';

  @override
  String get startingBalanceHint =>
      'पहिल्यैदेखि एकअर्कालाई दिनुपर्ने रकम। यसले कुनै खातामा असर गर्दैन।';

  @override
  String get theyOweMe => 'उहाँले मलाई दिनुपर्छ';

  @override
  String get iOweThem => 'मैले उहाँलाई दिनुपर्छ';

  @override
  String get owedYouBefore => 'तपाईंलाई दिनुपर्ने थियो';

  @override
  String get youOwedBefore => 'तपाईंले दिनुपर्ने थियो';

  @override
  String get startingBalanceDeleted => 'सुरुको ब्यालेन्स मेटियो';

  @override
  String get settled => 'हिसाब चुक्ता';

  @override
  String get iGave => 'मैले दिएँ';

  @override
  String get iReceived => 'मैले पाएँ';

  @override
  String get settleUp => 'हिसाब मिलाउनुहोस्';

  @override
  String get typeUdhaar => 'उधारो';

  @override
  String get saveUdhaar => 'उधारो सेभ गर्नुहोस्';

  @override
  String duplicatePersonName(String name) {
    return '$name पहिल्यै तपाईंको मानिसहरूको सूचीमा छ';
  }

  @override
  String get removePerson => 'व्यक्ति हटाउनुहोस्';

  @override
  String get personRemoved => 'व्यक्ति हटाइयो';

  @override
  String get noLedger => 'अहिलेसम्म कुनै इन्ट्री छैन';

  @override
  String get noLedgerBody => 'दिएको वा पाएको पैसा लेख्नुहोस्।';

  @override
  String get problemPerson => 'व्यक्ति छान्नुहोस्';

  @override
  String get problemCategory => 'श्रेणी छान्नुहोस्';

  @override
  String get repeat => 'दोहोर्‍याउने';

  @override
  String get repeatNever => 'कहिल्यै होइन';

  @override
  String get repeatDaily => 'दैनिक';

  @override
  String get repeatWeekly => 'साप्ताहिक';

  @override
  String get repeatMonthly => 'मासिक';

  @override
  String get repeatYearly => 'वार्षिक';

  @override
  String get remindMe => 'सम्झाउनुहोस्';

  @override
  String get remindMeHint => 'तोकिएको मितिमा सूचना';

  @override
  String get recurring => 'दोहोरिने';

  @override
  String get noRecurring => 'अहिलेसम्म केही दोहोरिँदैन';

  @override
  String get noRecurringBody =>
      'इन्ट्री थप्दा दोहोरिने बनाउन \"दोहोर्‍याउने\" थिच्नुहोस्।';

  @override
  String nextOn(String date) {
    return 'अर्को: $date';
  }

  @override
  String get stopRepeating => 'दोहोर्‍याउन रोक्नुहोस्';

  @override
  String get stoppedRepeating => 'दोहोर्‍याउन रोकियो';

  @override
  String get reminderTitle => 'आज तिर्नुपर्ने';

  @override
  String get toPayReminderTitle => 'आज तिर्नुपर्ने · तिर्न बाँकी';

  @override
  String get toPayRemindTooLate => 'आज बिहानको रिमाइन्डरको समय गइसक्यो';

  @override
  String reminderBody(String what, String amount) {
    return '$what · $amount';
  }

  @override
  String get remindersSection => 'रिमाइन्डर';

  @override
  String get dailyReminder => 'खर्च लेख्न सम्झाउनुहोस्';

  @override
  String get dailyReminderHint => 'केही नलेखेको दिन मात्र';

  @override
  String get dailyReminderTime => 'समय';

  @override
  String get dailyReminderTimeLearned => 'तपाईं प्रायः लेख्ने समय हेरेर';

  @override
  String get dailyReminderTimeFixed => 'हरेक दिन एउटै समय';

  @override
  String get dailyReminderTimeTitle => 'रिमाइन्डरको समय';

  @override
  String get dailyReminderAutomatic => 'स्वचालित';

  @override
  String dailyReminderAutomaticLearned(String time) {
    return 'करिब $time, तपाईं प्रायः लेख्ने समय हेरेर';
  }

  @override
  String dailyReminderAutomaticDefault(String time) {
    return '$time, तपाईं प्रायः कहिले लेख्नुहुन्छ भनेर थाहा नभएसम्म';
  }

  @override
  String get dailyReminderPick => 'समय छान्नुहोस्…';

  @override
  String get notificationsOff => 'खर्चाको सूचना बन्द छ';

  @override
  String get notificationsOffHint =>
      'तपाईंको फोनले रोकेको छ, त्यसैले रिमाइन्डर देखिन सक्दैन';

  @override
  String get allow => 'अनुमति दिनुहोस्';

  @override
  String get nudgeFirstTitle => 'आजबाट सुरु गर्नुहोस्';

  @override
  String get nudgeFirstBody =>
      'पहिलो खर्च लेख्नुहोस्। केही सेकेन्ड मात्र लाग्छ।';

  @override
  String get nudgeDailyTitle => 'आज केही खर्च भयो?';

  @override
  String get nudgeDailyBody => 'बिर्सनुअघि अहिले नै लेख्नुहोस्।';

  @override
  String get nudgeDailyTitle2 => 'आजको खर्च';

  @override
  String get nudgeDailyBody2 => 'एउटा छोटो इन्ट्रीले तपाईंको बजेट ठीक राख्छ।';

  @override
  String nudgeLapsedTitle(String day) {
    return '$day देखि केही लेखिएको छैन';
  }

  @override
  String get nudgeLapsedBody => 'एक मिनेटमै पूरा गर्नुहोस्: के-के खर्च भयो?';

  @override
  String get nudgeLapsedTitle2 => 'तपाईंको बजेटले तपाईंलाई सम्झिरहेको छ';

  @override
  String get nudgeLapsedBody2 =>
      'तपाईं कहाँ हुनुहुन्छ हेर्न यो हप्ताको खर्च लेख्नुहोस्।';

  @override
  String get nudgeLapsedTitle3 => 'अझै हिसाब राख्दै हुनुहुन्छ?';

  @override
  String get nudgeLapsedBody3 =>
      'खर्च गरेको लेख्नुहोस्, वा सेटिङमा गएर यी रिमाइन्डर बन्द गर्नुहोस्।';

  @override
  String get recurringEntry => 'दोहोरिने भुक्तानी';

  @override
  String get monthStart => 'महिना सुरु हुने दिन';

  @override
  String monthStartDay(int day) {
    return '$day गते';
  }

  @override
  String get monthStartHint =>
      'तपाईंको महिना कहिले सुरु हुन्छ: कुनै गते, वा अन्तिम कार्य दिन';

  @override
  String get periodDay => 'दिन';

  @override
  String get periodWeek => 'हप्ता';

  @override
  String get periodMonth => 'महिना';

  @override
  String get periodYear => 'वर्ष';

  @override
  String get periodCustom => 'आफ्नै';

  @override
  String get customRange => 'आफ्नै मिति…';

  @override
  String get kindSpending => 'खर्च';

  @override
  String get whereItWent => 'पैसा कहाँ गयो';

  @override
  String get whereItCameFrom => 'पैसा कहाँबाट आयो';

  @override
  String moreCategories(int count) {
    return '$count थप';
  }

  @override
  String get dayByDay => 'दिनअनुसार';

  @override
  String get monthByMonth => 'महिनाअनुसार';

  @override
  String get yearByYear => 'वर्षअनुसार';

  @override
  String avgPerDay(String amount) {
    return 'औसत $amount प्रतिदिन';
  }

  @override
  String avgPerMonth(String amount) {
    return 'औसत $amount प्रतिमहिना';
  }

  @override
  String avgPerYear(String amount) {
    return 'औसत $amount प्रतिवर्ष';
  }

  @override
  String changeVs(int pct, String period) {
    return '$period को तुलनामा $pct%';
  }

  @override
  String sameAs(String period) {
    return '$period जत्तिकै';
  }

  @override
  String get periodAll => 'सबै';

  @override
  String get allTime => 'सुरुदेखि';

  @override
  String get previousPeriod => 'अघिल्लो';

  @override
  String get nextPeriod => 'अर्को';

  @override
  String get balanceTrend => 'ब्यालेन्स';

  @override
  String get other => 'अन्य';

  @override
  String get noActivity => 'यो अवधिमा कुनै कारोबार छैन';

  @override
  String get noActivityBody =>
      'अर्को अवधि प्रयास गर्नुहोस् वा फिल्टर हटाउनुहोस्।';

  @override
  String get export => 'एक्सपोर्ट';

  @override
  String get exportScope => 'के एक्सपोर्ट गर्ने';

  @override
  String get exportView => 'यो दृश्य';

  @override
  String get exportAll => 'सबै कुरा';

  @override
  String get exportFormat => 'फर्म्याट';

  @override
  String get formatExcel => 'Excel';

  @override
  String get formatCsv => 'CSV';

  @override
  String get share => 'सेयर गर्नुहोस्';

  @override
  String get saveToDevice => 'फोनमा सेभ गर्नुहोस्';

  @override
  String savedFile(String name) {
    return '$name सेभ भयो';
  }

  @override
  String get exportFailed => 'फाइल बन्न सकेन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get exportHint =>
      'Hysab Kytab जस्तै कोलम, ताकि जुनसुकै बेला फेरि इम्पोर्ट गर्न सकियोस्।';

  @override
  String get exportAllSubtitle => 'तपाईंको पूरा इतिहास Excel वा CSV मा';

  @override
  String get eraseAll => 'सबै डेटा मेटाउनुहोस्';

  @override
  String get eraseAllHint =>
      'नयाँ सुरुवात गर्नुहोस्, जस्तै फेरि इम्पोर्ट गर्नुअघि';

  @override
  String get eraseAllTitle => 'सबै डेटा मेटाउने?';

  @override
  String get eraseAllMessage =>
      'यो फोनबाट हरेक प्रविष्टि, खाता, व्यक्ति, बजेट र रसिद मेटिनेछ र खर्चा नयाँ सिराबाट सुरु हुनेछ। तपाईंका सेटिङहरू रहनेछन्। पछि चाहिन सक्छ भने पहिले ब्याकअप लिनुहोस्।';

  @override
  String get eraseAllConfirm => 'सबै मेटाउनुहोस्';

  @override
  String get eraseAllDone => 'सबै मेटाइयो';

  @override
  String ofTotal(int percent) {
    return 'कुलको $percent%';
  }

  @override
  String get exportEverything => 'सबै कुरा एक्सपोर्ट गर्नुहोस्';

  @override
  String get lastBackup => 'पछिल्लो ब्याकअप';

  @override
  String lastBackupAt(String date, String place) {
    return '$date · $place';
  }

  @override
  String get noBackupYet => 'अहिलेसम्म ब्याकअप छैन';

  @override
  String get noBackupBody =>
      'अहिले नै ब्याकअप गर्नुहोस्, ताकि फोन हराए वा रिसेट भए पनि तपाईंको रेकर्ड नहराओस्।';

  @override
  String get placeFile => 'फाइल';

  @override
  String get placeDrive => 'Google Drive';

  @override
  String get placeDevice => 'यो फोन';

  @override
  String get backupNow => 'अहिले ब्याकअप गर्नुहोस्';

  @override
  String get backupToFile => 'ब्याकअप फाइलमा सेभ गर्नुहोस्';

  @override
  String get backupToFileHint =>
      'जहाँ पनि राख्नुहोस्: डाउनलोड, USB ड्राइभ, इमेल';

  @override
  String get backupToDrive => 'Google Drive मा ब्याकअप';

  @override
  String get backupToDriveHint => 'तपाईंकै Drive को “Kharcha Backups” फोल्डरमा';

  @override
  String get encryptBackup => 'पासफ्रेजले सुरक्षित गर्नुहोस्';

  @override
  String get encryptHint => 'AES-256। बिर्सिएको पासफ्रेज फिर्ता पाउन सकिँदैन।';

  @override
  String get passphrase => 'पासफ्रेज';

  @override
  String get passphraseHint => 'कम्तीमा 6 अक्षर';

  @override
  String get backupSaved => 'ब्याकअप सेभ भयो';

  @override
  String get backupUploaded => 'Google Drive मा ब्याकअप भयो';

  @override
  String get backupFailed =>
      'ब्याकअप पूरा भएन। तपाईंको डाटा जस्ताको तस्तै छ; फेरि प्रयास गर्नुहोस्।';

  @override
  String get autoBackupSection => 'स्वचालित';

  @override
  String get autoBackup => 'साप्ताहिक ब्याकअप';

  @override
  String get autoBackupHint =>
      'जोडिएको भए Google Drive मा, साथै एउटा कपी यो फोनमा';

  @override
  String get wifiOnly => 'Wi-Fi मा मात्र';

  @override
  String get wifiOnlyHint => 'Drive ब्याकअपका लागि मोबाइल डाटा नचलाउने';

  @override
  String get driveConnect => 'Google Drive जोड्नुहोस्';

  @override
  String get driveConnectHint =>
      'खर्चाले आफूले बनाएका ब्याकअप मात्र हेर्न सक्छ';

  @override
  String get driveDisconnect => 'छुटाउनुहोस्';

  @override
  String get driveUnavailable =>
      'यो संस्करणमा Google Drive सेटअप गरिएको छैन। फाइल ब्याकअप जहाँ पनि चल्छ।';

  @override
  String get driveFailed =>
      'Google Drive मा पुग्न सकिएन। इन्टरनेट जाँचेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get restoreSection => 'रिस्टोर';

  @override
  String get restoreFromFile => 'फाइलबाट रिस्टोर गर्नुहोस्';

  @override
  String get restoreFromDrive => 'Google Drive बाट रिस्टोर गर्नुहोस्';

  @override
  String get restoreFromDevice => 'यो फोनमा भएका कपी';

  @override
  String get restoreFromDeviceHint =>
      'हरेक हप्ता, र इम्पोर्ट वा रिस्टोर गर्नुअघि आफैं बन्छन्';

  @override
  String get noBackupsFound => 'कुनै ब्याकअप भेटिएन';

  @override
  String get restoreTitle => 'रिस्टोर';

  @override
  String get restoreMade => 'बनेको';

  @override
  String get restoreEntries => 'इन्ट्री';

  @override
  String get restoreDates => 'मितिहरू';

  @override
  String get restoreApp => 'एप संस्करण';

  @override
  String get encryptedBackup => 'पासफ्रेजले सुरक्षित';

  @override
  String get restoreMode => 'कसरी रिस्टोर गर्ने';

  @override
  String get modeReplace => 'बदल्नुहोस्';

  @override
  String get modeReplaceHint => 'यो फोनको डाटा ब्याकअपले बदलिन्छ।';

  @override
  String get modeMerge => 'गाभ्नुहोस्';

  @override
  String get modeMergeHint =>
      'यो फोनको डाटा राख्नुहोस् र ब्याकअपमा भएको तर यहाँ नभएको थप्नुहोस्। दुवैमा एउटै इन्ट्री भए, पछिल्लो सम्पादन रहन्छ।';

  @override
  String get restoreReplaceButton => 'मेरो डाटा बदल्नुहोस्';

  @override
  String get restoreMergeButton => 'मेरो डाटामा गाभ्नुहोस्';

  @override
  String get safetyCopyNote =>
      'पहिले तपाईंको अहिलेको डाटाको एउटा कपी यो फोनमा राखिन्छ।';

  @override
  String get restoring => 'रिस्टोर हुँदैछ…';

  @override
  String get restoreDone => 'रिस्टोर पूरा भयो';

  @override
  String get restoreVerified =>
      'हरेक फाइलको चेकसम मिल्यो र डाटाबेसको जाँच सफल भयो।';

  @override
  String restoreSummary(int accounts, int entries, int receipts) {
    return '$accounts खाता · $entries इन्ट्री · $receipts रसिद';
  }

  @override
  String get failNotBackup => 'यो खर्चाको ब्याकअप फाइल होइन।';

  @override
  String get failNewer =>
      'यो ब्याकअप खर्चाको नयाँ संस्करणबाट हो। एप अपडेट गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get failPassphrase => 'त्यो पासफ्रेजले यो ब्याकअप खुलेन।';

  @override
  String get failDamaged =>
      'यो ब्याकअप बिग्रिएको छ: चेकसम मिलेन। तपाईंको डाटा जस्ताको तस्तै छ।';

  @override
  String get failIntegrity =>
      'यो ब्याकअपको डाटाबेस बिग्रिएको छ। तपाईंको डाटा जस्ताको तस्तै छ।';

  @override
  String get failConflict =>
      'यो ब्याकअप गाभ्न सकिएन। तपाईंको डाटा जस्ताको तस्तै छ; बरु \"बदल्नुहोस्\" प्रयास गर्नुहोस्।';

  @override
  String get importTitle => 'इम्पोर्ट';

  @override
  String get importTile => 'Hysab Kytab बाट इम्पोर्ट';

  @override
  String get importTileHint => 'खर्चाका एक्सपोर्ट र अन्य CSV फाइल पनि';

  @override
  String get importIntro =>
      'Hysab Kytab मा More → Export → Export All खोल्नुहोस्, अनि त्यो फाइल यहाँ छान्नुहोस्। खर्चाका एक्सपोर्ट र अरू एपका CSV फाइल पनि चल्छन्।';

  @override
  String get chooseFile => 'फाइल छान्नुहोस्';

  @override
  String get reading => 'पढ्दैछ…';

  @override
  String get importUnreadable =>
      'यो फाइल पढ्न सकिएन। Excel (.xls, .xlsx) वा CSV फाइल छान्नुहोस्।';

  @override
  String get importEmpty => 'यो फाइलमा कुनै इन्ट्री भेटिएन।';

  @override
  String get importBackupFile =>
      'यो एपको ब्याकअप (.db) हो, जुन इम्पोर्ट गर्न सकिँदैन। Hysab Kytab मा More → Export → Export All खोलेर Excel फाइल सेभ गर्नुहोस्, अनि त्यो फाइल यहाँ छान्नुहोस्।';

  @override
  String get importEncrypted =>
      'यो फाइल पासवर्डले सुरक्षित छ। यसलाई Excel वा Google Sheets मा खोल्नुहोस्, पासवर्ड बिना एउटा प्रति सेभ गर्नुहोस्, अनि त्यो प्रति यहाँ छान्नुहोस्।';

  @override
  String get mapColumns => 'कोलम मिलाउनुहोस्';

  @override
  String get mapColumnsHint =>
      'कुन कोलममा के छ, खर्चालाई बताउनुहोस्। प्रकारको कोलम नभए ऋणात्मक रकम खर्च मानिन्छ।';

  @override
  String get colAmount => 'रकम';

  @override
  String get colType => 'प्रकार';

  @override
  String get notInFile => 'फाइलमा छैन';

  @override
  String get dateOrder => 'मितिको क्रम';

  @override
  String get defaultAccount => 'खाता नभएका पङ्क्तिका लागि खाता';

  @override
  String get continueLabel => 'अगाडि बढ्नुहोस्';

  @override
  String get importReady => 'इम्पोर्टका लागि तयार';

  @override
  String importNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नयाँ इन्ट्री',
      one: '1 नयाँ इन्ट्री',
      zero: 'कुनै नयाँ इन्ट्री छैन',
    );
    return '$_temp0';
  }

  @override
  String importAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पहिल्यै इम्पोर्ट भएका',
      one: '1 पहिल्यै इम्पोर्ट भएको',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पङ्क्ति हेर्नुपर्ने',
      one: '1 पङ्क्ति हेर्नुपर्ने',
    );
    return '$_temp0';
  }

  @override
  String warnUnreadable(int row) {
    return 'पङ्क्ति $row: मिति वा रकम पढ्न सकिएन, त्यसैले छोडियो';
  }

  @override
  String warnUnpaired(int row, String account) {
    return 'पङ्क्ति $row: जोडी नभएको ट्रान्सफर, $account मा समायोजनको रूपमा राखियो';
  }

  @override
  String warnZeroAmount(int row) {
    return 'पङ्क्ति $row: रकम 0 छ, त्यसैले छोडियो';
  }

  @override
  String warnNoAccount(int row, String account) {
    return 'पङ्क्ति $row: खाताको नाम छैन, त्यसैले $account मा राखियो';
  }

  @override
  String warnNoDate(int row, String tag) {
    return 'पङ्क्ति $row: फाइलमा मिति छैन, त्यसैले माथिको पङ्क्तिको दिनमा राखियो, ट्याग $tag';
  }

  @override
  String get tagDateMissing => 'मिति छैन';

  @override
  String get namesTitle => 'खाता र मानिसहरू';

  @override
  String get namesHint =>
      'Hysab Kytab ले मानिसहरूलाई खाताको रूपमा राख्छ। को व्यक्ति हो चिन्ह लगाउनुहोस्, उसका ट्रान्सफर उधारो बन्छन्।';

  @override
  String get roleAccount => 'खाता';

  @override
  String get rolePerson => 'व्यक्ति';

  @override
  String get nameExisting => 'पहिल्यै खर्चामा छ';

  @override
  String nameEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इन्ट्री',
      one: '1 इन्ट्री',
      zero: 'सुरुको ब्यालेन्स मात्र',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'इम्पोर्ट गर्नुहोस्';

  @override
  String get importing => 'इम्पोर्ट हुँदैछ…';

  @override
  String get importDone => 'इम्पोर्ट पूरा भयो';

  @override
  String get reportImported => 'इम्पोर्ट भएका';

  @override
  String get reportDuplicates => 'पहिल्यै भएका';

  @override
  String get reportSkipped => 'इम्पोर्ट नभएका';

  @override
  String get reportAccounts => 'नयाँ खाता';

  @override
  String get reportPeople => 'नयाँ मानिस';

  @override
  String get reportCategories => 'नयाँ श्रेणी';

  @override
  String skipBetweenPeople(int row) {
    return 'पङ्क्ति $row: दुई व्यक्तिबीचको ट्रान्सफर इम्पोर्ट भएन';
  }

  @override
  String skipPersonAdjustment(int row) {
    return 'पङ्क्ति $row: व्यक्तिमा जोडी नभएको ट्रान्सफर इम्पोर्ट भएन';
  }

  @override
  String skipSameAccount(int row) {
    return 'पङ्क्ति $row: एउटै खाताबाट सोही खातामा ट्रान्सफर इम्पोर्ट भएन';
  }

  @override
  String get importNothingNew => 'यो फाइलको सबै कुरा पहिल्यै खर्चामा छ।';

  @override
  String get importFailed =>
      'इम्पोर्ट पूरा भएन। केही बदलिएन; फेरि प्रयास गर्नुहोस्।';

  @override
  String get backupNudgeTitle => 'आफ्नो डाटाको ब्याकअप गर्नुहोस्';

  @override
  String get backupNudgeNever => 'तपाईंले अहिलेसम्म ब्याकअप गर्नुभएको छैन।';

  @override
  String backupNudgeDays(int days) {
    return 'पछिल्लो ब्याकअप $days दिनअघि।';
  }

  @override
  String get integrityTitle => 'तपाईंको डाटामा ध्यान दिनुपर्छ';

  @override
  String get integrityBody =>
      'सुरक्षा जाँचमा बिग्रिएको भेटियो। सुरक्षित रहन ब्याकअपबाट रिस्टोर गर्नुहोस्।';

  @override
  String get monthStartLastWorking => 'अन्तिम कार्य दिन';

  @override
  String get haptics => 'भाइब्रेसन';

  @override
  String get hapticsHint => 'छान्दा, सेभ गर्दा वा मेटाउँदा हल्का कम्पन';

  @override
  String get appLock => 'एप लक';

  @override
  String get appLockHint => 'खर्चा खोल्न पिन, फिंगरप्रिन्ट वा अनुहार';

  @override
  String get on => 'अन';

  @override
  String get off => 'अफ';

  @override
  String get turnOnLock => 'एप लक अन गर्नुहोस्';

  @override
  String get choosePin => '4 अङ्कको पिन छान्नुहोस्';

  @override
  String get confirmPin => 'फेरि लेख्नुहोस्';

  @override
  String get pinMismatch => 'ती मिलेनन्। फेरि प्रयास गर्नुहोस्।';

  @override
  String get enterPin => 'आफ्नो पिन लेख्नुहोस्';

  @override
  String get currentPin => 'आफ्नो अहिलेको पिन लेख्नुहोस्';

  @override
  String get wrongPin => 'गलत पिन';

  @override
  String pinPaused(String time) {
    return 'धेरै पटक प्रयास भयो। $time पछि फेरि प्रयास गर्नुहोस्।';
  }

  @override
  String get forgotPin => 'पिन बिर्सनुभयो?';

  @override
  String get forgotPinReason =>
      'खर्चाको लक बन्द गर्न यो तपाईं नै हो भनी पुष्टि गर्नुहोस्';

  @override
  String get lockTurnedOff =>
      'एप लक बन्द छ। नयाँ पिन थप → एप लकमा राख्न सक्नुहुन्छ।';

  @override
  String get unlockReason => 'खर्चा अनलक गर्नुहोस्';

  @override
  String get useBiometrics => 'फिंगरप्रिन्ट वा अनुहार';

  @override
  String get useBiometricsHint => 'पिन नलेखी खोल्नुहोस्';

  @override
  String get changePin => 'पिन बदल्नुहोस्';

  @override
  String get turnOffLock => 'एप लक बन्द गर्नुहोस्';

  @override
  String get lockAfter => 'कहिले लक हुने';

  @override
  String get lockAfterHint => 'खर्चा कति बेर ब्याकग्राउन्डमा रहन सक्छ';

  @override
  String get lockImmediately => 'तुरुन्तै';

  @override
  String lockSeconds(int n) {
    return '$n सेकेन्ड';
  }

  @override
  String lockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मिनेट',
      one: '1 मिनेट',
    );
    return '$_temp0';
  }

  @override
  String get lockIsOn => 'एप लक अन छ';

  @override
  String get pinChanged => 'पिन बदलियो';

  @override
  String get welcomeTitle => 'तपाईंको पैसा कहाँ जान्छ, थाहा पाउनुहोस्';

  @override
  String get welcomeBody =>
      'केही सेकेन्डमै खर्च लेख्नुहोस्। कुल हिसाब, बजेट र रिपोर्ट खर्चाले सम्हाल्छ।';

  @override
  String get promiseOffline => 'इन्टरनेटबिना चल्छ। साइन अप कहिल्यै चाहिँदैन।';

  @override
  String get promiseBackup => 'ब्याकअप तपाईंको फोन वा तपाईंकै Google Drive मा';

  @override
  String get promisePayday => 'तलब आउने दिनअनुसार चल्ने बजेट';

  @override
  String get promiseFree => 'निःशुल्क, विज्ञापन कहिल्यै छैन';

  @override
  String get setupTitle => 'आफ्नै बनाउनुहोस्';

  @override
  String get setupBody => 'यी सबै पछि \"थप\" मा जहिले पनि बदल्न सक्नुहुन्छ।';

  @override
  String get country => 'देश';

  @override
  String get countryHint => 'खाता थप्दा तपाईंको देशका बैंक र वालेट देखाउँछ';

  @override
  String get countryOther => 'अन्य / अन्तर्राष्ट्रिय';

  @override
  String get banksIn => 'बैंक र वालेट:';

  @override
  String get mostUsedFirst => 'धेरै चलाएको पहिले';

  @override
  String get mostUsedFirstOn => 'धेरै चलाउने खाता पहिले, होममा पनि';

  @override
  String get categoriesMostUsedOn => 'प्रविष्टि थप्दा धेरै चलाउने वर्ग पहिले';

  @override
  String get mostUsedFirstOff => 'आफ्नै क्रम: ह्यान्डल तानेर मिलाउनुहोस्';

  @override
  String get yourOrder => 'आफ्नै क्रम';

  @override
  String get toPay => 'तिर्न बाँकी';

  @override
  String get toPayEmptyTitle => 'तिर्न केही बाँकी छैन';

  @override
  String get toPayEmptyBody =>
      'अझै तिर्न बाँकी कुरा, जस्तै दान, कुनै बिल वा वाचा गरेको पैसा, यहाँ लेख्नुहोस् ताकि नबिर्सियोस्।';

  @override
  String get toPayAllDone => 'सबै तिरियो। सूची खाली छ।';

  @override
  String get addToPay => 'तिर्नुपर्ने कुरा थप्नुहोस्';

  @override
  String get editToPay => 'तिर्न बाँकी';

  @override
  String get toPayWhat => 'केका लागि';

  @override
  String get toPayWhatHint => 'दान, स्कुल फी, सीतालाई उपहार…';

  @override
  String get toPayWhatRequired => 'केका लागि हो, लेख्नुहोस्';

  @override
  String get amountLabel => 'रकम';

  @override
  String get noDueDate => 'मिति छैन';

  @override
  String get dueToday => 'आज तिर्नुपर्ने';

  @override
  String dueOn(String date) {
    return '$date मा तिर्नुपर्ने';
  }

  @override
  String overdueSince(String date) {
    return '$date देखि बाँकी';
  }

  @override
  String get categoryLater => 'श्रेणी (ऐच्छिक)';

  @override
  String get stillToPay => 'अझै तिर्न बाँकी';

  @override
  String get pay => 'तिर्नुहोस्';

  @override
  String get paid => 'तिरियो';

  @override
  String paidOn(String date) {
    return '$date मा तिरियो';
  }

  @override
  String get markPaidNoEntry => 'इन्ट्री नथपी तिरेको चिन्ह लगाउनुहोस्';

  @override
  String get toPayMarkedPaid => 'तिरेको चिन्ह लगाइयो';

  @override
  String get markNotPaid => 'फेरि सूचीमा';

  @override
  String get markNotPaidHint => 'यसको इन्ट्री रहन्छ; चाहिए छुट्टै मेटाउनुहोस्';

  @override
  String get deleteToPayTitle => 'यो मेटाउने?';

  @override
  String get deleteToPayBody =>
      'यो तपाईंको \"तिर्न बाँकी\" सूचीबाट हट्छ। यसका लागि पहिल्यै लेखिएको इन्ट्री रहन्छ।';

  @override
  String get homeCurrency => 'मुद्रा';

  @override
  String get homeCurrencyHint => 'कुल रकम र नयाँ खाताका लागि';

  @override
  String get extrasTitle => 'केही थप कुरा';

  @override
  String get extrasBody => 'दुवै ऐच्छिक हुन्।';

  @override
  String get extrasImport => 'Hysab Kytab बाट आउँदै हुनुहुन्छ?';

  @override
  String get extrasImportHint => 'आफ्नो पुरानो रेकर्ड एकैपटक ल्याउनुहोस्';

  @override
  String get extrasLock => 'खर्चालाई पिनले लक गर्नुहोस्';

  @override
  String get extrasLockHint => 'वा फिंगरप्रिन्ट वा अनुहारले';

  @override
  String get howToUse => 'खर्चा कसरी चलाउने';

  @override
  String tourProgress(int step, int total) {
    return '$total मध्ये $step';
  }

  @override
  String get tourAddTitle => 'इन्ट्री थप्नुहोस्';

  @override
  String get tourAddBody =>
      '+ थिचेर खर्च वा आम्दानी, आफ्ना खाताबीचको ट्रान्सफर, वा दिएको र फिर्ता पाएको उधारो लेख्नुहोस्।';

  @override
  String get tourSummaryTitle => 'एक नजरमा तपाईंको महिना';

  @override
  String get tourSummaryBody =>
      'तपाईंसँग कति छ, र यो महिना कति आयो र कति गयो। विवरण हेर्न कुनै रकममा ट्याप गर्नुहोस्।';

  @override
  String get tourEyeTitle => 'रकम लुकाउनुहोस् वा देखाउनुहोस्';

  @override
  String get tourEyeBody =>
      'वरपरका मानिसबाट ब्यालेन्स लुकाउन आँखामा ट्याप गर्नुहोस्। सधैं लुकाएर खोल्न \"थप\" मा \"ब्यालेन्स लुकाउनुहोस्\" अन गर्नुहोस्।';

  @override
  String get tourAccountsTitle => 'तपाईंका खाताहरू';

  @override
  String get tourAccountsBody =>
      'नगद, बैंक र वालेट, तिनका ब्यालेन्ससहित। नयाँ थप्न वा बदल्न \"खाताहरू\" मा ट्याप गर्नुहोस्।';

  @override
  String get tourTransactionsBody =>
      'एक पटकमा एक महिना, नयाँ पहिले। तीरले अरू महिनामा लैजान्छ; चिपले छान्नुहोस् वा खोज्नुहोस्। सम्पादन गर्न इन्ट्रीलाई दायाँ स्वाइप गर्नुहोस्, मेटाउन बायाँ।';

  @override
  String get tourReportsBody =>
      'तपाईंको पैसा कहाँ जान्छ भन्ने चार्ट, जुनसुकै महिना, वर्ष वा छानेका मितिका लागि।';

  @override
  String get tourMoreBody =>
      'बजेट, मानिसहरू (उधारो), ब्याकअप र सेटिङ। यो परिचय यहाँबाट जहिले पनि फेरि हेर्न सक्नुहुन्छ।';

  @override
  String get skip => 'छोड्नुहोस्';

  @override
  String get next => 'अर्को';

  @override
  String get startUsing => 'खर्चा चलाउन सुरु गर्नुहोस्';

  @override
  String get categories => 'श्रेणीहरू';

  @override
  String get addCategory => 'श्रेणी थप्नुहोस्';

  @override
  String get editCategory => 'श्रेणी सम्पादन';

  @override
  String get categoryName => 'नाम';

  @override
  String get categoryIcon => 'आइकन';

  @override
  String get categoryArchived => 'श्रेणी आर्काइभ भयो';

  @override
  String duplicateCategoryName(String name) {
    return '$name नामको श्रेणी पहिल्यै छ';
  }

  @override
  String get noCategories => 'यहाँ अहिलेसम्म कुनै श्रेणी छैन';

  @override
  String get about => 'बारेमा';

  @override
  String version(String version) {
    return 'संस्करण $version';
  }

  @override
  String get noAds =>
      'विज्ञापन कहिल्यै छैन। तपाईंले ब्याकअप नगरेसम्म तपाईंको डाटा तपाईंकै फोनमा रहन्छ।';

  @override
  String get logosNotice =>
      'बैंक र वालेटका लोगोहरू तिनका मालिकका हुन् र तपाईंका खाताहरू सजिलै भेट्टाउन मात्र देखाइन्छन्। खर्चाको यीमध्ये कुनैसँग सम्बन्ध छैन। यदि तपाईं यीमध्ये कुनैको प्रतिनिधित्व गर्नुहुन्छ र त्यसको लोगो हटाउन चाहनुहुन्छ भने हामीलाई सम्पर्क गर्नुहोस्, हामी हटाइदिनेछौं।';

  @override
  String get whatsNew => 'नयाँ के छ';

  @override
  String get contactUs => 'सम्पर्क गर्नुहोस्';

  @override
  String get contactUsHint =>
      'हामीलाई इमेल गर्नुहोस्, छोटो प्राविधिक रिपोर्टसहित';

  @override
  String get copyDiagnostics => 'प्राविधिक विवरण कपी गर्नुहोस्';

  @override
  String get diagnosticsCopied =>
      'विवरण कपी भयो। आफ्नो सन्देशमा पेस्ट गर्नुहोस्।';

  @override
  String get supportSubject => 'खर्चा सपोर्ट';

  @override
  String get hideBalancesHint =>
      'एप सधैं कुल रकम र ब्यालेन्स लुकाएर खोल्नुहोस्';

  @override
  String get copyDiagnosticsHint =>
      'हामीलाई पठाउने सन्देशमा पेस्ट गर्न छोटो प्राविधिक रिपोर्ट';

  @override
  String get noAccounts =>
      'अहिलेसम्म कुनै खाता छैन। लेख्न सुरु गर्न एउटा थप्नुहोस्।';

  @override
  String get bioFaceId => 'Face ID';

  @override
  String get bioTouchId => 'Touch ID';

  @override
  String get bioFace => 'फेस अनलक';

  @override
  String get bioFingerprint => 'फिंगरप्रिन्ट';

  @override
  String offerBiometricTitle(String name) {
    return '$name बाट अनलक गर्ने?';
  }

  @override
  String get offerBiometricBody =>
      'पिन लेख्नभन्दा छिटो। तपाईंको पिन पनि चलिरहन्छ।';

  @override
  String useBiometricNamed(String name) {
    return '$name प्रयोग गर्नुहोस्';
  }

  @override
  String get notNow => 'अहिले होइन';

  @override
  String enableBiometricReason(String name) {
    return 'खर्चाका लागि $name अन गर्न पुष्टि गर्नुहोस्';
  }

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get privacyPolicyHint => 'खर्चाले के राख्छ, र कहाँ';

  @override
  String get showBalancesReason => 'आफ्नो ब्यालेन्स देखाउनुहोस्';

  @override
  String get deleteEntryTitle => 'यो इन्ट्री मेटाउने?';

  @override
  String get deleteEntryBody =>
      'यो तपाईंको ब्यालेन्स र रिपोर्टबाट हट्छ। तुरुन्तै फिर्ता ल्याउन सक्नुहुन्छ।';

  @override
  String get searchPeople => 'मानिस खोज्नुहोस्';

  @override
  String get sortLargest => 'ठूलो रकम पहिले';

  @override
  String get sortSmallest => 'सानो रकम पहिले';

  @override
  String get sortName => 'नामअनुसार';

  @override
  String get sortBy => 'क्रम';

  @override
  String get nobodyOwesYou => 'अहिले कसैले तपाईंलाई केही दिनुपर्दैन।';

  @override
  String get youOweNobody => 'अहिले तपाईंले कसैलाई केही दिनुपर्दैन।';

  @override
  String get noneSettled => 'अहिलेसम्म कसैसँग हिसाब चुक्ता भएको छैन।';

  @override
  String noPeopleMatch(String query) {
    return '“$query” सँग मिल्ने कोही छैन';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जना',
      one: '1 जना',
    );
    return '$_temp0';
  }

  @override
  String get split => 'बाँड्नुहोस्';

  @override
  String get splitWith => 'कोसँग बाँड्ने';

  @override
  String splitTitle(String amount) {
    return '$amount बाँड्नुहोस्';
  }

  @override
  String get splitHint =>
      'तपाईंको भाग खर्चको रूपमा सेभ हुन्छ। हरेक व्यक्तिको भाग तपाईंले दिएको उधारोको रूपमा सेभ हुन्छ।';

  @override
  String get splitYou => 'तपाईं';

  @override
  String get splitEqually => 'बराबर बाँड्नुहोस्';

  @override
  String splitLeft(String amount) {
    return 'अझै $amount बाँड्न बाँकी';
  }

  @override
  String splitOver(String amount) {
    return 'बिलभन्दा $amount बढी';
  }

  @override
  String splitAddsUp(String amount) {
    return 'जम्मा $amount';
  }

  @override
  String get saveSplit => 'बाँडफाँट सेभ गर्नुहोस्';

  @override
  String settleAmount(String amount) {
    return '$amount चुक्ता गर्नुहोस्';
  }

  @override
  String get theyPaidBack => 'उहाँले फिर्ता दिनुभयो';

  @override
  String get theyPaidBackHint => 'पाएको पैसा आफ्नो कुनै खातामा लेख्नुहोस्';

  @override
  String get iPaidBack => 'मैले फिर्ता दिएँ';

  @override
  String get iPaidBackHint => 'दिएको पैसा आफ्नो कुनै खाताबाट लेख्नुहोस्';

  @override
  String get writeItOff => 'मिनाहा गर्नुहोस्';

  @override
  String get writeItOffHint => 'यो रकम फिर्ता आउँदैन। कुनै खातामा फरक पर्दैन।';

  @override
  String get theyLetItGo => 'उहाँले मिनाहा गर्नुभयो';

  @override
  String get theyLetItGoHint =>
      'अब तपाईंले यो तिर्नुपर्दैन। कुनै खातामा फरक पर्दैन।';

  @override
  String get writeOff => 'मिनाहा';

  @override
  String writeOffBody(String name) {
    return '$nameबाट यो रकम फिर्ता आउने छैन।';
  }

  @override
  String forgiveBody(String name) {
    return '$nameले यो रकम मिनाहा गर्नुभयो। अब तपाईंले यो तिर्नुपर्दैन।';
  }

  @override
  String get writeOffWhole => 'पूरा बाँकी रकम। केही भागका लागि घटाउनुहोस्।';

  @override
  String writeOffTooMuch(String amount) {
    return 'बढीमा $amount';
  }

  @override
  String writeOffNoAccounts(String name) {
    return 'तपाईंका खाता जस्ताका तस्तै रहन्छन्। यसले $nameले तपाईंलाई दिनुपर्ने हिसाब मात्र बन्द गर्छ, र यसलाई खर्चमा गनिँदैन।';
  }

  @override
  String get forgiveNoAccounts =>
      'तपाईंका खाता जस्ताका तस्तै रहन्छन्। यसलाई आम्दानीमा गनिँदैन।';

  @override
  String writeOffAction(String amount) {
    return '$amount मिनाहा गर्नुहोस्';
  }

  @override
  String forgiveAction(String amount) {
    return '$amount मिनाहा भएको लेख्नुहोस्';
  }

  @override
  String get writtenOff => 'मिनाहा गरिएको';

  @override
  String get forgiven => 'मिनाहा पाएको';

  @override
  String get writeOffDeleted => 'मिनाहा मेटियो';

  @override
  String get forgivenToYou => 'तपाईंलाई मिनाहा गरिएको';

  @override
  String get updateTitle => 'खर्चा अपडेट गर्ने बेला भयो';

  @override
  String get updateBody =>
      'यो संस्करण अब चल्दैन। खर्चा चलाइरहन अपडेट गर्नुहोस्; तपाईंले लेखेको सबै तपाईंकै फोनमा रहन्छ।';

  @override
  String get updateNow => 'अपडेट गर्नुहोस्';

  @override
  String get shareApp => 'खर्चा सेयर गर्नुहोस्';

  @override
  String get shareAppHint => 'साथीलाई भन्नुहोस्';

  @override
  String shareAppText(String link) {
    return 'म मेरो खर्चको हिसाब खर्चामा राख्छु। यो निःशुल्क छ, इन्टरनेटबिना चल्छ र विज्ञापन छैन: $link';
  }

  @override
  String get rateApp => 'खर्चालाई रेटिङ दिनुहोस्';

  @override
  String get rateAppHint => 'Google Play मा';

  @override
  String get moreApps => 'हाम्रा अरू एपहरू';

  @override
  String get ratingTitle => 'Google Play मा खर्चालाई रेटिङ दिने?';

  @override
  String get ratingBody =>
      'तपाईंको रेटिङले अरूलाई यो भेट्टाउन मद्दत गर्छ। केही सेकेन्ड मात्र लाग्छ।';

  @override
  String get ratingRate => 'रेटिङ दिनुहोस्';

  @override
  String get ratingLater => 'अहिले होइन';

  @override
  String get chooseMonth => 'महिना छान्नुहोस्';

  @override
  String get moneyIn => 'आएको';

  @override
  String get moneyOut => 'गएको';

  @override
  String get accountBalance => 'ब्यालेन्स';

  @override
  String get moneyInThisMonth => 'यो महिना आएको';

  @override
  String budgetOf(String amount) {
    return 'बजेट $amount';
  }

  @override
  String get noBudgetYet => 'यो महिनाको बजेट छैन';

  @override
  String get noOverallBudget => 'समग्र बजेट छैन';

  @override
  String leftThisMonth(String amount) {
    return 'यो महिना $amount बाँकी';
  }

  @override
  String overThisMonth(String amount) {
    return 'यो महिना $amount बढी';
  }

  @override
  String openedAt(String amount) {
    return 'महिनाको सुरु $amount';
  }

  @override
  String get backToThisMonth => 'यो महिनामा फर्कनुहोस्';

  @override
  String toPayDue(String title, String date) {
    return '$title, $date मा तिर्नुपर्ने';
  }

  @override
  String toPayWasDue(String title, String date) {
    return '$title, $date मा तिर्नुपर्थ्यो';
  }

  @override
  String moreToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count थप',
      one: '+1 थप',
    );
    return '$_temp0';
  }

  @override
  String toPayTotal(String amount) {
    return '$amount तिर्न बाँकी';
  }

  @override
  String get sortNewest => 'नयाँ पहिले';

  @override
  String get sortOldest => 'पुरानो पहिले';

  @override
  String get sortShortNewest => 'नयाँ';

  @override
  String get sortShortOldest => 'पुरानो';

  @override
  String get sortShortLargest => 'ठूलो';

  @override
  String get sortShortSmallest => 'सानो';

  @override
  String get splitCategories => 'श्रेणीमा बाँड्नुहोस्';

  @override
  String get addCategoryLine => 'श्रेणी थप्नुहोस्';

  @override
  String leftToAssign(String amount) {
    return '$amount छुट्याउन बाँकी';
  }

  @override
  String overTotal(String amount) {
    return 'कुलभन्दा $amount बढी';
  }

  @override
  String get problemSplit => 'भागहरूको जोड कुल रकमबराबर हुनुपर्छ';

  @override
  String get toPersonLink => 'यो खाता होइन, व्यक्ति हो';

  @override
  String get toAccountLink => 'यो व्यक्ति होइन, खाता हो';

  @override
  String moveToPeople(String name) {
    return '$nameलाई मानिसहरूमा सार्नुहोस्';
  }

  @override
  String moveToAccounts(String name) {
    return '$nameलाई खाताहरूमा सार्नुहोस्';
  }

  @override
  String moveToPeopleIntro(String name) {
    return '$name खाताहरूबाट हटेर मानिसहरूमा जान्छ। यसका इन्ट्रीहरू उधारो बन्छन्:';
  }

  @override
  String moveToPeopleJoins(String name) {
    return '$name खाताहरूबाट हटेर मानिसहरूमा पहिल्यै भएको $nameसँग गाभिन्छ। यसका इन्ट्रीहरू उधारो बन्छन्:';
  }

  @override
  String moveToAccountsIntro(String name) {
    return '$name मानिसहरूबाट हटेर खाता बन्छ। उसका उधारो ट्रान्सफर बन्छन्:';
  }

  @override
  String convertTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ट्रान्सफर',
      one: '1 ट्रान्सफर',
    );
    return '$_temp0';
  }

  @override
  String convertLoansWith(String name) {
    return '$nameसँगको उधारो';
  }

  @override
  String get convertStarting => 'सुरुको ब्यालेन्स';

  @override
  String convertStartingOf(String name) {
    return '$nameको सुरुको ब्यालेन्स';
  }

  @override
  String get convertStartingAccount => 'खाताको सुरुको ब्यालेन्स';

  @override
  String convertPaidByCount(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nameले तिरेका $count',
      one: '$nameले तिरेको 1',
    );
    return '$_temp0';
  }

  @override
  String get convertBorrowedSpent => 'उधारो लिएर खर्च गरिएको';

  @override
  String convertCorrectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सच्याइ',
      one: '1 सच्याइ',
    );
    return '$_temp0';
  }

  @override
  String get convertWriteOffs => 'मिनाहा गरिएका रकम';

  @override
  String convertLoansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count उधारो',
      one: '1 उधारो',
    );
    return '$_temp0';
  }

  @override
  String convertTransfersWith(String name) {
    return '$nameसँगका ट्रान्सफर';
  }

  @override
  String convertWriteOffsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनाहा',
      one: '1 मिनाहा',
    );
    return '$_temp0';
  }

  @override
  String get convertCorrections => 'ब्यालेन्स सच्याइ';

  @override
  String convertThroughTitle(String name) {
    return '$nameले तपाईंका लागि तिरेको रकम कुन खाताबाट लेख्ने:';
  }

  @override
  String convertThroughHint(String account) {
    return '$accountको ब्यालेन्स बदलिँदैन: हरेक रकम पहिले उधारो आउँछ, अनि खर्च हुन्छ।';
  }

  @override
  String get convertAccountType => 'खाताको प्रकार';

  @override
  String get convertAfter => 'पछि';

  @override
  String personOwesYou(String name, String amount) {
    return '$nameले तपाईंलाई $amount दिनुपर्छ';
  }

  @override
  String youOwePerson(String name, String amount) {
    return 'तपाईंले $nameलाई $amount दिनुपर्छ';
  }

  @override
  String personSettled(String name) {
    return '$nameसँग हिसाब चुक्ता छ';
  }

  @override
  String get convertBackupNote =>
      'पहिले यो फोनमा ब्याकअप सेभ हुन्छ। पहिलेजस्तै बनाउन त्यसलाई रिस्टोर गर्नुहोस्।';

  @override
  String convertBlockedRepeating(String name) {
    return 'दोहोरिने इन्ट्रीहरूले $name प्रयोग गर्छन्। पहिले तिनलाई बदल्नुहोस् वा रोक्नुहोस्: थप → दोहोरिने।';
  }

  @override
  String convertBlockedCurrencies(String name) {
    return '$nameका रकम एकभन्दा बढी मुद्रामा छन्, त्यसैले यो गर्न सकिँदैन।';
  }

  @override
  String convertBlockedNoThrough(String currency, String name) {
    return '$nameले तिरेको रकम लेख्न अर्को $currency खाता छैन। पहिले एउटा थप्नुहोस्।';
  }

  @override
  String convertBlockedName(String name) {
    return '$name नामको खाता पहिल्यै छ। पहिले तीमध्ये एउटाको नाम बदल्नुहोस्।';
  }

  @override
  String convertDonePerson(String name) {
    return '$name अब मानिसहरूमा छ';
  }

  @override
  String convertDoneAccount(String name) {
    return '$name अब खाता हो';
  }

  @override
  String get convertFailed => 'सार्न सकिएन। केही बदलिएन।';

  @override
  String get betweenPeople => 'मानिसहरूबीच';

  @override
  String get transferChoose => 'खाता वा व्यक्ति';

  @override
  String transferOwesYou(String amount) {
    return 'तपाईंलाई $amount दिनुपर्ने';
  }

  @override
  String transferYouOwe(String amount) {
    return 'तपाईंले $amount दिनुपर्ने';
  }

  @override
  String transferLoanReceived(String person, String amount, String account) {
    return 'उधारोको रूपमा सेभ: $personले तपाईंलाई $amount $accountमा दिनुभयो';
  }

  @override
  String transferLoanGiven(String person, String amount, String account) {
    return 'उधारोको रूपमा सेभ: तपाईंले $personलाई $amount $accountबाट दिनुभयो';
  }

  @override
  String get swap => 'साट्नुहोस्';

  @override
  String get recordedThrough => 'कुन खाताबाट लेखिएको';

  @override
  String throughUnchanged(String account) {
    return '$accountबाट लेखिएको; यसको ब्यालेन्स बदलिँदैन।';
  }

  @override
  String paidForYou(String from, String to) {
    return '$fromले तपाईंका लागि $toलाई तिरेको';
  }

  @override
  String paidForYouAmount(String from, String to, String amount) {
    return '$fromले तपाईंका लागि $toलाई $amount तिरेको';
  }

  @override
  String owesYouAmount(String amount) {
    return 'तपाईंलाई $amount दिनुपर्ने';
  }

  @override
  String youOweAmount(String amount) {
    return 'तपाईंले $amount दिनुपर्ने';
  }

  @override
  String get problemSamePerson => 'दुई फरक व्यक्ति छान्नुहोस्';

  @override
  String paidForMe(String name) {
    return 'मेरा लागि $nameलाई तिरेको';
  }

  @override
  String paidByForMe(String name) {
    return '$nameले मेरा लागि तिरेको';
  }

  @override
  String deletePeopleTransferBody(String from, String to) {
    return 'यसले दुवैतर्फ मेटाउँछ: $fromले $toलाई तिरेको।';
  }

  @override
  String splitPart(int index, int count) {
    return '$count मध्ये $index';
  }

  @override
  String splitAcross(int count) {
    return '$count श्रेणीमा बाँडिएको';
  }

  @override
  String get deleteSplitTitle => 'पूरा बाँडफाँट मेटाउने?';

  @override
  String deleteSplitBody(int count) {
    return 'यो इन्ट्रीका सबै $count भाग मेटिन्छन्। फिर्ता ल्याउन सक्नुहुन्छ।';
  }

  @override
  String get splitIncomplete => 'हरेक लाइनमा श्रेणी र रकम चाहिन्छ';

  @override
  String get updateAvailableTitle => 'नयाँ संस्करण तयार छ';

  @override
  String get updateAvailableBody =>
      'नयाँ सुधार र सुविधाका लागि खर्चा अपडेट गर्नुहोस्। तपाईंले एप चलाइरहँदा यो डाउनलोड हुन्छ।';

  @override
  String get updateDownloaded => 'अपडेट डाउनलोड भयो';

  @override
  String get restart => 'रिस्टार्ट गर्नुहोस्';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get languageBengali => 'বাংলা';

  @override
  String get shareReport => 'रिपोर्ट सेयर गर्नुहोस्';

  @override
  String shareReportHint(String name) {
    return '$nameसँगको सबै हिसाबको PDF विवरण';
  }

  @override
  String get reportPeriod => 'अवधि';

  @override
  String get reportThisWeek => 'यो हप्ता';

  @override
  String get reportThisMonth => 'यो महिना';

  @override
  String get reportLastMonth => 'गत महिना';

  @override
  String get reportLast3Months => 'पछिल्लो 3 महिना';

  @override
  String get reportThisYear => 'यो वर्ष';

  @override
  String get reportFrom => 'देखि';

  @override
  String get reportTo => 'सम्म';

  @override
  String get reportYourName => 'रिपोर्टमा तपाईंको नाम (ऐच्छिक)';

  @override
  String reportEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इन्ट्री',
      one: '1 इन्ट्री',
      zero: 'कुनै इन्ट्री छैन',
    );
    return '$_temp0';
  }

  @override
  String get sharePdf => 'PDF सेयर गर्नुहोस्';

  @override
  String get pdfStatement => 'हिसाब विवरण';

  @override
  String pdfMadeOn(String date) {
    return '$date मा बनाइएको';
  }

  @override
  String pdfBetween(String me, String name) {
    return '$me र $nameबीच';
  }

  @override
  String get pdfBroughtForward => 'अघिल्लो बाँकी';

  @override
  String pdfGivenTo(String name) {
    return '$nameलाई दिएको';
  }

  @override
  String pdfReceivedFrom(String name) {
    return '$nameबाट पाएको';
  }

  @override
  String get pdfDetails => 'विवरण';

  @override
  String get pdfGiven => 'दिएको';

  @override
  String get pdfReceived => 'पाएको';

  @override
  String get pdfBalance => 'बाँकी';

  @override
  String pdfOwesYou(String name) {
    return '$nameले तपाईंलाई दिनुपर्ने';
  }

  @override
  String pdfOwesMe(String name, String me) {
    return '$nameले $meलाई दिनुपर्ने';
  }

  @override
  String pdfYouOwe(String name) {
    return 'तपाईंले $nameलाई दिनुपर्ने';
  }

  @override
  String pdfMeOwes(String me, String name) {
    return '$meले $nameलाई दिनुपर्ने';
  }

  @override
  String get pdfMadeWith => 'खर्चा एपबाट बनाइएको';

  @override
  String get pdfPitch =>
      'खर्च र उधारोको निःशुल्क एप। Google Play बाट लिनुहोस्।';

  @override
  String get pdfScan => 'खर्चा लिन स्क्यान गर्नुहोस्';

  @override
  String pdfPage(int page, int total) {
    return '$total मध्ये पृष्ठ $page';
  }

  @override
  String shareAccountHint(String name) {
    return '$nameको हिसाबको PDF विवरण';
  }

  @override
  String get pdfAccountStatement => 'खाताको विवरण';

  @override
  String get pdfMoneyIn => 'आएको रकम';

  @override
  String get pdfMoneyOut => 'गएको रकम';

  @override
  String get closingBalance => 'अन्तिम ब्यालेन्स';

  @override
  String reportBalance(String amount) {
    return 'ब्यालेन्स $amount';
  }

  @override
  String get sendFeedback => 'प्रतिक्रिया पठाउनुहोस्';

  @override
  String get sendFeedbackHint => 'सुझाव, समस्या, अनुरोध';

  @override
  String get feedbackIntro => 'सुझाव, समस्या, जे पनि। हामी हरेक सन्देश पढ्छौं।';

  @override
  String get feedbackIdea => 'सुझाव';

  @override
  String get feedbackProblem => 'समस्या';

  @override
  String get feedbackMessageHint => 'खर्चालाई के कुराले अझ राम्रो बनाउँछ?';

  @override
  String get feedbackContact =>
      'इमेल वा WhatsApp, जवाफ चाहनुहुन्छ भने (ऐच्छिक)';

  @override
  String get feedbackWhatsSent =>
      'एपको संस्करण र फोनको सिस्टम संस्करणसँग पठाइन्छ, अरू केही होइन।';

  @override
  String get feedbackSend => 'पठाउनुहोस्';

  @override
  String get feedbackEmail => 'बरु इमेल गर्नुहोस्';

  @override
  String get feedbackThanks =>
      'धन्यवाद! हाम्रो जवाफ थप → तपाईंका सन्देशहरूमा देखिनेछ।';

  @override
  String get feedbackQueued => 'सेभ भयो। इन्टरनेट आएपछि पठाइनेछ।';

  @override
  String get feedbackFailed =>
      'पठाउन सकिएन। फेरि प्रयास गर्नुहोस्, वा इमेल गर्नुहोस्।';

  @override
  String get feedbackTooMany =>
      'तपाईंले केही सन्देश पठाइसक्नुभयो। केही बेरपछि फेरि प्रयास गर्नुहोस्।';

  @override
  String get feedbackDuplicate => 'तपाईंले यो सन्देश पहिले नै पठाइसक्नुभयो।';

  @override
  String get yourMessages => 'तपाईंका सन्देशहरू';

  @override
  String get yourMessagesHint => 'खर्चा टोलीका जवाफहरू';

  @override
  String get yourMessagesNew => 'टोलीले जवाफ दियो';

  @override
  String get kharchaTeam => 'खर्चा टोली';

  @override
  String get teamReplied => 'खर्चा टोलीले जवाफ दियो';

  @override
  String get messageUpdated => 'तपाईंको सन्देशमा नयाँ जानकारी छ';

  @override
  String get openMessages => 'खोल्नुहोस्';

  @override
  String get messageYou => 'तपाईं';

  @override
  String get stepSent => 'पठाइयो';

  @override
  String get stepSeen => 'हेरियो';

  @override
  String get stepReplied => 'जवाफ दियो';

  @override
  String get stepFixed => 'मिलाइयो';

  @override
  String get stepAdded => 'थपियो';

  @override
  String get stepDone => 'भयो';

  @override
  String get stepClosed => 'बन्द';

  @override
  String get replyAction => 'जवाफ दिनुहोस्';

  @override
  String get replyHint => 'जवाफ लेख्नुहोस्…';

  @override
  String get replyFull =>
      'यो कुराकानी भरियो। प्रतिक्रिया पठाउनुहोस् बाट नयाँ सन्देश पठाउनुहोस्।';

  @override
  String get replyTooSoon => 'फेरि जवाफ दिनुअघि केही सेकेन्ड पर्खनुहोस्।';

  @override
  String get replyRefused => 'तपाईंको जवाफ पठाउन सकिएन।';

  @override
  String get noMessages => 'अहिलेसम्म कुनै सन्देश छैन';

  @override
  String get noMessagesBody =>
      'थप → प्रतिक्रिया पठाउनुहोस् बाट हामीलाई सुझाव वा समस्या पठाउनुहोस्, हाम्रा जवाफहरू यहाँ देखिनेछन्।';

  @override
  String feedbackSubject(String kind) {
    return 'Kharcha feedback: $kind';
  }

  @override
  String get sendFileTitle => 'यो फाइल हामीलाई पठाउनुहोस्';

  @override
  String get sendFileBody =>
      'यो किन इम्पोर्ट भएन हेरेर ठीक गर्न। निर्णय तपाईंको हो; पठाउनुहोस् नथिचेसम्म केही जाँदैन।';

  @override
  String get sendFileAction => 'पठाउनुहोस्';

  @override
  String get sendFileConfirmTitle => 'यो फाइल Kharcha टोलीलाई पठाउने?';

  @override
  String get sendFileConfirmBody =>
      'यो फाइलमा तपाईंका प्रविष्टिहरू छन्: नाम, रकम र नोट। यसलाई Kharcha टोलीले मात्र खोल्न सक्छ। हामी यसलाई यो इम्पोर्ट ठीक गर्न मात्र प्रयोग गर्छौं, र ठीक भएपछि मेटाउँछौं। चाँडै मेटाउन, प्रतिक्रिया पठाउनुहोस् बाट हामीलाई लेख्नुहोस्।';

  @override
  String get sendFileConfirm => 'फाइल पठाउनुहोस्';

  @override
  String get sendFileSending => 'पठाउँदै…';

  @override
  String get sendFileSent => 'पठाइयो। धन्यवाद, हामी हेरेर अपडेटमा ठीक गर्छौं।';

  @override
  String get sendFileQueued => 'तपाईं अनलाइन हुँदा पठाइनेछ।';

  @override
  String get sendFileTooLarge =>
      'यो फाइल यहाँबाट पठाउन धेरै ठूलो छ (4 MB भन्दा बढी)। यसलाई इमेल गर्नुहोस्।';

  @override
  String get sendFileFailed =>
      'पठाउन सकिएन। इन्टरनेट जाँचेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get importKharchaBackup =>
      'यो Kharcha को ब्याकअप हो। ब्याकअप इम्पोर्ट होइन, रिस्टोर गरिन्छ: रिस्टोर गर्दा एपमा भएको सबै ब्याकअपले बदलिन्छ।';

  @override
  String get restoreThisBackup => 'यो ब्याकअप रिस्टोर गर्नुहोस्';

  @override
  String get logo => 'लोगो';

  @override
  String get logoFromName => 'नामबाट';

  @override
  String logoFromNameFound(String bank) {
    return '$bank · नामबाट';
  }

  @override
  String get logoNoneFound => 'नाममा कुनै बैंक छैन: आफैं छान्नुहोस्';

  @override
  String get logoNone => 'लोगो छैन';

  @override
  String get logoPhoto => 'तपाईंको तस्बिर';

  @override
  String get logoChoosePhoto => 'फोटोबाट छान्नुहोस्';

  @override
  String get logoOtherCountries => 'अन्य देश';

  @override
  String get logoPhotoFailed =>
      'यो तस्बिर प्रयोग गर्न सकिएन। अर्को प्रयास गर्नुहोस्।';

  @override
  String get warranties => 'वारेन्टी';

  @override
  String get warranty => 'वारेन्टी';

  @override
  String get warrantyNone => 'छैन';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महिना',
      one: '1 महिना',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्ष',
      one: '1 वर्ष',
    );
    return '$_temp0';
  }

  @override
  String get warrantyPickEnd => 'अन्तिम मिति छान्नुहोस्';

  @override
  String get warrantyItem => 'सामान';

  @override
  String get warrantyItemHint => 'फ्रिज, फोन, एसी…';

  @override
  String get warrantyItemRequired => 'सामानको नाम लेख्नुहोस्';

  @override
  String warrantyEndsRemind(String date) {
    return '$date मा सकिन्छ · हामी 30 र 7 दिन अगाडि सम्झाउनेछौं';
  }

  @override
  String warrantyEnds(String date) {
    return '$date मा सकिन्छ';
  }

  @override
  String warrantyEndedOn(String date) {
    return '$date मा सकियो';
  }

  @override
  String get warrantyEnded => 'सकियो';

  @override
  String get warrantyEndsToday => 'आज सकिन्छ';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाँकी',
      one: '1 दिन बाँकी',
    );
    return '$_temp0';
  }

  @override
  String get warrantyEndingSoon => 'छिट्टै सकिने';

  @override
  String get warrantyActive => 'चालु';

  @override
  String warrantyUntil(String date) {
    return '$date सम्म';
  }

  @override
  String get addWarranty => 'वारेन्टी थप्नुहोस्';

  @override
  String get editWarranty => 'वारेन्टी सम्पादन';

  @override
  String get warrantyShop => 'पसल';

  @override
  String get warrantyShopHint => 'कहाँबाट किन्नुभयो (ऐच्छिक)';

  @override
  String get warrantyBoughtOn => 'किनेको मिति';

  @override
  String get warrantyLength => 'वारेन्टी अवधि';

  @override
  String get warrantyPrice => 'मूल्य (ऐच्छिक)';

  @override
  String get warrantyPhotos => 'फोटो';

  @override
  String get warrantyPhotosHint => 'रसिद र वारेन्टी कार्ड';

  @override
  String get addPhoto => 'फोटो थप्नुहोस्';

  @override
  String get warrantiesEmptyTitle => 'अहिलेसम्म कुनै वारेन्टी छैन';

  @override
  String get warrantiesEmptyBody =>
      'हरेक वारेन्टीको अन्तिम मिति र रसिद यहाँ राख्नुहोस्, सकिनुअघि हामी सम्झाउनेछौं। कुनै खर्चमा पनि \"अरू थप्नुहोस्\" बाट वारेन्टी थप्न सक्नुहुन्छ।';

  @override
  String get deleteWarrantyTitle => 'यो वारेन्टी मेटाउने?';

  @override
  String get deleteWarrantyBody => 'यसका फोटो पनि मेटिनेछन्।';

  @override
  String get deleteLinkedWarrantyBody => 'खर्च र यसका रसिद रहनेछन्।';

  @override
  String get warrantyDeleted => 'वारेन्टी मेटियो';

  @override
  String warrantyReminderTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'वारेन्टी $days दिनमा सकिँदैछ',
      one: 'वारेन्टी भोलि सकिँदैछ',
    );
    return '$_temp0';
  }

  @override
  String warrantyReminderBody(String item, String date) {
    return '$item · $date मा सकिन्छ';
  }

  @override
  String warrantyEndingCount(int count) {
    return '$count छिट्टै सकिने';
  }

  @override
  String get warrantyFromExpenseHint => 'फोटो खर्चका रसिदबाट आउँछन्।';

  @override
  String get arrangeHome => 'होम मिलाउनुहोस्';

  @override
  String get arrangeHomeHint =>
      'खण्डलाई ह्यान्डलबाट तान्नुहोस्, वा लुकाउनुहोस्';

  @override
  String get homeHide => 'लुकाउनुहोस्';

  @override
  String homeMove(String section) {
    return '$section सार्नुहोस्';
  }

  @override
  String get addToHome => 'होममा थप्नुहोस्';

  @override
  String get homeAllShown => 'सबै होममा छ।';

  @override
  String get homeReset => 'पहिलेजस्तै';

  @override
  String get homeSectionSummary => 'नेट वर्थ कार्ड';

  @override
  String get homeSectionQuickActions => 'छिटो बटन';

  @override
  String get spendingByCategory => 'वर्ग अनुसार खर्च';

  @override
  String get warrantiesEndingSoon => 'छिट्टै सकिने वारेन्टी';

  @override
  String get homeAboutSummary => 'नेट वर्थ, आम्दानी र खर्च, बजेट';

  @override
  String get homeAboutQuickActions => 'प्रविष्टि छिटो थप्ने बटन';

  @override
  String get homeAboutAccounts => 'हरेक खाता र यसको ब्यालेन्स';

  @override
  String get homeAboutAttention => 'सीमा नजिकका बजेट, तिर्नुपर्ने, उधारो';

  @override
  String get homeAboutRecent => 'तपाईंका पछिल्ला प्रविष्टि';

  @override
  String get homeAboutSpending => 'महिनाको खर्च, ठूलो पहिले';

  @override
  String get homeAboutPeople => 'कसले तिर्नुपर्छ, कसलाई तिर्नुपर्छ';

  @override
  String homeAboutWarranties(int days) {
    return '$days दिनभित्र सकिने';
  }

  @override
  String get homeAboutToPay => 'अझै तिर्न बाँकी, छिट्टैको पहिले';

  @override
  String get homeAboutRecurring => 'अर्को दोहोरिने भुक्तानी';

  @override
  String get homeAboutBudgets => 'यो महिना हरेक वर्गको बजेट';

  @override
  String get homeSectionEmpty => 'अहिले यहाँ केही छैन';

  @override
  String get quickActionsChoose => 'छान्नुहोस्';

  @override
  String quickActionsAtLeast(int count) {
    return 'कम्तीमा $count राख्नुहोस्';
  }

  @override
  String get homeMoveHandle => 'सार्नुहोस्';

  @override
  String get arrangeIntroTitle => 'नयाँ: होम आफ्नो तरिकाले मिलाउनुहोस्';

  @override
  String get arrangeIntroBody =>
      'होम मिलाउनुहोस् थिच्नुहोस्, वा कुनै खण्ड थिचिराख्नुहोस्: खण्ड सार्नुहोस्, लुकाउनुहोस्, र खर्च, मान्छे र वारेन्टी जस्ता नयाँ खण्ड थप्नुहोस्।';

  @override
  String get tryIt => 'प्रयोग गर्नुहोस्';

  @override
  String get duplicate => 'कपी बनाउनुहोस्';

  @override
  String get duplicateEllipsis => 'कपी बनाउनुहोस्…';

  @override
  String get duplicateHint => 'एउटा कपी खुल्छ, पहिले मिति वा अरू केही बदल्न';

  @override
  String duplicateNote(String date) {
    return '$date को इन्ट्रीको कपी';
  }

  @override
  String get addAgainToday => 'आज फेरि थप्नुहोस्';

  @override
  String get addAgainTodayHint =>
      'आजको मितिमा कपी सेभ हुन्छ, फिर्ता पनि गर्न सकिन्छ';

  @override
  String get addedAgain => 'आजको लागि फेरि थपियो';

  @override
  String get compactLists => 'कम्प्याक्ट सूची';

  @override
  String get compactListsHint =>
      'साना पङ्क्ति, ताकि स्क्रिनमा धेरै इन्ट्री देखियोस्';

  @override
  String get homeCard => 'होम कार्ड';

  @override
  String get homeCardGreen => 'हरियो';

  @override
  String get homeCardDeep => 'गाढा हरियो';

  @override
  String addToAccount(String account) {
    return '$account मा थप्नुहोस्';
  }

  @override
  String get addHere => 'यहाँ थप्नुहोस्';

  @override
  String get calculator => 'क्याल्कुलेटर';

  @override
  String calculatorUse(String amount) {
    return '$amount प्रयोग गर्नुहोस्';
  }

  @override
  String get currencyCommon => 'सामान्य';

  @override
  String get currencyAll => 'सबै मुद्राहरू';

  @override
  String get fileNotOpened =>
      'यो फाइल खुल्न सकेन। यो Google Drive वा अर्को एपमा छ भने पहिले फोनमा डाउनलोड गर्नुहोस्, अनि फेरि छान्नुहोस्।';
}

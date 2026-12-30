// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'खर्चा';

  @override
  String get greetingMorning => 'सुप्रभात';

  @override
  String get greetingAfternoon => 'शुभ दोपहर';

  @override
  String get greetingEvening => 'शुभ संध्या';

  @override
  String get navHome => 'होम';

  @override
  String get navTransactions => 'लेन-देन';

  @override
  String get navAdd => 'जोड़ें';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get navMore => 'और';

  @override
  String get addTransactionTitle => 'लेन-देन जोड़ें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get homeEmpty =>
      'आपका महीना एक नज़र में: बैलेंस, बजट और हाल के खर्चे।';

  @override
  String get transactionsEmpty =>
      'हर खर्च, आमदनी और ट्रांसफ़र, दिन के हिसाब से।';

  @override
  String get reportsEmpty =>
      'किसी भी तारीख़ की रेंज के चार्ट, आपकी पूरी हिस्ट्री के साथ।';

  @override
  String get addEmpty => 'तीन टैप में खर्च लिखें।';

  @override
  String get settingsAppearance => 'दिखावट';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsHint => 'रिमाइंडर, करेंसी, प्राइवेसी, थीम, भाषा';

  @override
  String get settingsMoney => 'पैसा';

  @override
  String get settingsPrivacy => 'प्राइवेसी';

  @override
  String get backupAndData => 'बैकअप और डेटा';

  @override
  String get yourData => 'आपका डेटा';

  @override
  String backedUpDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन पहले बैकअप हुआ',
      one: 'कल बैकअप हुआ',
      zero: 'आज बैकअप हुआ',
    );
    return '$_temp0';
  }

  @override
  String budgetUsed(int pct) {
    return '$pct% इस्तेमाल';
  }

  @override
  String get budgetUsedShort => 'इस्तेमाल';

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बजट',
      one: '1 बजट',
    );
    return '$_temp0';
  }

  @override
  String get typeExpense => 'खर्च';

  @override
  String get typeIncome => 'आमदनी';

  @override
  String get typeTransfer => 'ट्रांसफ़र';

  @override
  String get actionLoan => 'उधार';

  @override
  String get actionInvest => 'निवेश';

  @override
  String get save => 'सेव करें';

  @override
  String get done => 'हो गया';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get undo => 'वापस लें';

  @override
  String get edit => 'एडिट करें';

  @override
  String get delete => 'डिलीट करें';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get deleted => 'लेन-देन डिलीट हो गया';

  @override
  String get noCategory => 'कोई कैटेगरी नहीं';

  @override
  String get category => 'कैटेगरी';

  @override
  String get account => 'अकाउंट';

  @override
  String get fromAccount => 'से';

  @override
  String get toAccount => 'को';

  @override
  String get paidFrom => 'किस अकाउंट से';

  @override
  String get receivedIn => 'किस अकाउंट में';

  @override
  String get whenLabel => 'कब';

  @override
  String get otherDay => 'कोई और';

  @override
  String get pickDay => 'दिन चुनें';

  @override
  String get addMore => 'और जोड़ें';

  @override
  String get date => 'तारीख़';

  @override
  String get note => 'नोट';

  @override
  String get notePlaceholder => 'नोट लिखें';

  @override
  String get tags => 'टैग';

  @override
  String get tagsHint => 'कॉमा से अलग करें, जैसे ऑफ़िस, लंच';

  @override
  String get receipts => 'रसीदें';

  @override
  String get addReceipt => 'रसीद जोड़ें';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get chooseFromGallery => 'गैलरी से चुनें';

  @override
  String get receives => 'मिलेंगे';

  @override
  String rateLabel(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get problemAmount => 'रकम लिखें';

  @override
  String get problemAccount => 'अकाउंट चुनें';

  @override
  String get problemDestination => 'चुनें कि पैसा कहाँ जाएगा';

  @override
  String get problemSameAccount => 'दो अलग-अलग अकाउंट चुनें';

  @override
  String get problemConversion => 'मिलने वाली रकम लिखें';

  @override
  String get receiptFailed => 'यह फ़ोटो नहीं जुड़ सकी। कोई और फ़ोटो आज़माएँ।';

  @override
  String get search => 'खोजें';

  @override
  String get searchHint => 'नोट, रकम, कैटेगरी या टैग';

  @override
  String get filterType => 'टाइप';

  @override
  String get filter => 'फ़िल्टर';

  @override
  String get clearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get kindAll => 'सभी';

  @override
  String get kindExpenses => 'खर्चे';

  @override
  String get kindTransfers => 'ट्रांसफ़र';

  @override
  String get noEntriesThisMonth => 'इस महीने कुछ नहीं';

  @override
  String get noEntriesThisMonthBody => 'इस महीने की एंट्री यहाँ दिखेंगी।';

  @override
  String get showPeriod => 'दिखाएँ';

  @override
  String get pickMonth => 'महीना चुनें…';

  @override
  String get filterAccount => 'अकाउंट';

  @override
  String get filterCategory => 'कैटेगरी';

  @override
  String get filterTag => 'टैग';

  @override
  String get noTransactions => 'अभी कोई लेन-देन नहीं';

  @override
  String get noTransactionsBody => 'अपना पहला खर्च लिखने के लिए + दबाएँ।';

  @override
  String get noMatches => 'कुछ नहीं मिला';

  @override
  String get noMatchesBody => 'कुछ और खोजें या फ़िल्टर हटाएँ।';

  @override
  String get addTransaction => 'लेन-देन जोड़ें';

  @override
  String get editTransaction => 'लेन-देन एडिट करें';

  @override
  String get transferTitle => 'ट्रांसफ़र';

  @override
  String get exchangeRate => 'एक्सचेंज रेट';

  @override
  String get accounts => 'अकाउंट';

  @override
  String get addAccount => 'अकाउंट जोड़ें';

  @override
  String get accountsAsGrid => 'ग्रिड में दिखाएँ';

  @override
  String get accountsAsRow => 'एक पंक्ति में दिखाएँ';

  @override
  String get newAccount => 'नया अकाउंट';

  @override
  String get editAccount => 'अकाउंट एडिट करें';

  @override
  String get accountName => 'नाम';

  @override
  String get accountType => 'टाइप';

  @override
  String get currency => 'करेंसी';

  @override
  String get openingBalance => 'शुरुआती बैलेंस';

  @override
  String get excludeFromTotal => 'नेट वर्थ में न जोड़ें';

  @override
  String get excludeFromTotalHint =>
      'बचत या वह पैसा जिसमें से आप खर्च नहीं करते';

  @override
  String get archive => 'आर्काइव करें';

  @override
  String get archived => 'आर्काइव';

  @override
  String get restore => 'वापस लाएँ';

  @override
  String get netWorth => 'नेट वर्थ';

  @override
  String get netWorthLoans => 'उधार शामिल करें';

  @override
  String get netWorthLoansHint =>
      'जो लोगों से मिलना है, उसमें से जो आपको देना है घटाकर';

  @override
  String get custom => 'कस्टम';

  @override
  String get customHint => 'कोई और बैंक, वॉलेट या कैश';

  @override
  String duplicateAccountName(String name) {
    return '$name नाम का अकाउंट पहले से है';
  }

  @override
  String get nameRequired => 'नाम लिखें';

  @override
  String get invalidAmount => 'सही रकम लिखें';

  @override
  String get notInTotal => 'कुल में शामिल नहीं';

  @override
  String get accountTypeCash => 'कैश';

  @override
  String get accountTypeBank => 'बैंक';

  @override
  String get accountTypeWallet => 'वॉलेट';

  @override
  String get accountTypeCard => 'कार्ड';

  @override
  String get accountTypeSavings => 'बचत';

  @override
  String get chooseAccount => 'अकाउंट चुनें';

  @override
  String get chooseCategory => 'कैटेगरी चुनें';

  @override
  String get thisCycle => 'यह महीना';

  @override
  String get income => 'आमदनी';

  @override
  String get spent => 'खर्च';

  @override
  String get spentThisMonth => 'इस महीने का खर्च';

  @override
  String spentIn(String period) {
    return 'खर्च · $period';
  }

  @override
  String get gotIt => 'ठीक है';

  @override
  String get recent => 'हाल के';

  @override
  String get needsAttention => 'ध्यान दें';

  @override
  String overdueCount(int count) {
    return '$count की तारीख़ निकल गई';
  }

  @override
  String get seeAll => 'सब देखें';

  @override
  String get hideBalances => 'बैलेंस छिपाएँ';

  @override
  String get showBalances => 'बैलेंस दिखाएँ';

  @override
  String get yourMoney => 'आपका पैसा';

  @override
  String get accountArchived => 'अकाउंट आर्काइव हो गया';

  @override
  String get saveExpense => 'खर्च सेव करें';

  @override
  String get saveIncome => 'आमदनी सेव करें';

  @override
  String get saveTransfer => 'ट्रांसफ़र सेव करें';

  @override
  String get allCategories => 'सभी';

  @override
  String tagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count टैग',
      one: '1 टैग',
    );
    return '$_temp0';
  }

  @override
  String receiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रसीदें',
      one: '1 रसीद',
    );
    return '$_temp0';
  }

  @override
  String get receipt => 'रसीद';

  @override
  String get budgets => 'बजट';

  @override
  String get overallBudget => 'कुल';

  @override
  String get overallBudgetHint => 'इस महीने का सारा खर्च';

  @override
  String get addBudget => 'बजट जोड़ें';

  @override
  String get setBudget => 'बजट तय करें';

  @override
  String get editBudget => 'बजट एडिट करें';

  @override
  String get removeBudget => 'बजट हटाएँ';

  @override
  String get copyLastMonth => 'पिछले महीने से कॉपी करें';

  @override
  String copiedBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बजट कॉपी हुए',
      one: '1 बजट कॉपी हुआ',
      zero: 'पिछले महीने कोई बजट नहीं था',
    );
    return '$_temp0';
  }

  @override
  String get noBudgets => 'अभी कोई बजट नहीं';

  @override
  String get noBudgetsBody =>
      'महीने या किसी कैटेगरी की लिमिट तय करें, और खर्च के साथ उसे भरते देखें।';

  @override
  String budgetLeft(String amount) {
    return '$amount बाकी';
  }

  @override
  String budgetOver(String amount) {
    return '$amount ज़्यादा';
  }

  @override
  String get budgetLimit => 'महीने की लिमिट';

  @override
  String get previousCycle => 'पिछला महीना';

  @override
  String get nextCycle => 'अगला महीना';

  @override
  String get people => 'लोग';

  @override
  String get youllReceive => 'आपको मिलने हैं';

  @override
  String get youOwe => 'आपको देने हैं';

  @override
  String get addPerson => 'व्यक्ति जोड़ें';

  @override
  String get personName => 'नाम';

  @override
  String get person => 'व्यक्ति';

  @override
  String get choosePerson => 'व्यक्ति चुनें';

  @override
  String get noPeople => 'अभी कोई उधार नहीं';

  @override
  String get noPeopleBody =>
      'किसी ऐसे व्यक्ति को जोड़ें जिसे आप उधार देते हैं या जिससे उधार लेते हैं।';

  @override
  String get owesYou => 'आपको मिलने हैं';

  @override
  String get youOweThem => 'आपको देने हैं';

  @override
  String get startingBalance => 'शुरुआती बैलेंस';

  @override
  String get startingBalanceOptional => 'शुरुआती बैलेंस (वैकल्पिक)';

  @override
  String get startingBalanceHint =>
      'जो पैसे आपस में पहले से लेने-देने थे। इससे किसी अकाउंट पर असर नहीं पड़ता।';

  @override
  String get theyOweMe => 'मुझे मिलने हैं';

  @override
  String get iOweThem => 'मुझे देने हैं';

  @override
  String get owedYouBefore => 'आपको मिलने थे';

  @override
  String get youOwedBefore => 'आपको देने थे';

  @override
  String get startingBalanceDeleted => 'शुरुआती बैलेंस डिलीट हो गया';

  @override
  String get settled => 'हिसाब बराबर';

  @override
  String get iGave => 'मैंने दिए';

  @override
  String get iReceived => 'मुझे मिले';

  @override
  String get settleUp => 'हिसाब बराबर करें';

  @override
  String get typeUdhaar => 'उधार';

  @override
  String get saveUdhaar => 'उधार सेव करें';

  @override
  String duplicatePersonName(String name) {
    return '$name पहले से आपके लोगों में है';
  }

  @override
  String get removePerson => 'व्यक्ति हटाएँ';

  @override
  String get personRemoved => 'व्यक्ति हटा दिया गया';

  @override
  String get noLedger => 'अभी कोई एंट्री नहीं';

  @override
  String get noLedgerBody => 'दिए या मिले पैसे लिखें।';

  @override
  String get problemPerson => 'व्यक्ति चुनें';

  @override
  String get problemCategory => 'कैटेगरी चुनें';

  @override
  String get repeat => 'दोहराएँ';

  @override
  String get repeatNever => 'कभी नहीं';

  @override
  String get repeatDaily => 'रोज़';

  @override
  String get repeatWeekly => 'हर हफ़्ते';

  @override
  String get repeatMonthly => 'हर महीने';

  @override
  String get repeatYearly => 'हर साल';

  @override
  String get remindMe => 'याद दिलाएँ';

  @override
  String get remindMeHint => 'तय तारीख़ पर नोटिफ़िकेशन';

  @override
  String get recurring => 'बार-बार वाले';

  @override
  String get noRecurring => 'अभी कुछ भी दोहराया नहीं जा रहा';

  @override
  String get noRecurringBody =>
      'एंट्री जोड़ते समय उसे दोहराने के लिए दोहराएँ दबाएँ।';

  @override
  String nextOn(String date) {
    return 'अगला: $date';
  }

  @override
  String get stopRepeating => 'दोहराना बंद करें';

  @override
  String get stoppedRepeating => 'दोहराना बंद हो गया';

  @override
  String get reminderTitle => 'आज की तारीख़ है';

  @override
  String get toPayReminderTitle => 'आज की तारीख़ है · चुकाना है';

  @override
  String get toPayRemindTooLate => 'आज सुबह के रिमाइंडर का समय निकल चुका है';

  @override
  String reminderBody(String what, String amount) {
    return '$what · $amount';
  }

  @override
  String get remindersSection => 'रिमाइंडर';

  @override
  String get dailyReminder => 'खर्च लिखना याद दिलाएँ';

  @override
  String get dailyReminderHint => 'सिर्फ़ उन दिनों जब आपने कुछ नहीं लिखा';

  @override
  String get dailyReminderTime => 'समय';

  @override
  String get dailyReminderTimeLearned =>
      'आप आमतौर पर जिस समय लिखते हैं, उसके हिसाब से';

  @override
  String get dailyReminderTimeFixed => 'हर दिन एक ही समय';

  @override
  String get dailyReminderTimeTitle => 'रिमाइंडर का समय';

  @override
  String get dailyReminderAutomatic => 'ऑटोमैटिक';

  @override
  String dailyReminderAutomaticLearned(String time) {
    return 'लगभग $time, आप आमतौर पर जिस समय लिखते हैं उसके हिसाब से';
  }

  @override
  String dailyReminderAutomaticDefault(String time) {
    return '$time, जब तक पता न चले कि आप आमतौर पर कब लिखते हैं';
  }

  @override
  String get dailyReminderPick => 'समय चुनें…';

  @override
  String get notificationsOff => 'खर्चा के नोटिफ़िकेशन बंद हैं';

  @override
  String get notificationsOffHint =>
      'आपका फ़ोन इन्हें रोक रहा है, इसलिए रिमाइंडर नहीं दिख सकते';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get nudgeFirstTitle => 'आज से शुरू करें';

  @override
  String get nudgeFirstBody => 'अपना पहला खर्च लिखें। बस कुछ सेकंड लगते हैं।';

  @override
  String get nudgeDailyTitle => 'आज कुछ खर्च किया?';

  @override
  String get nudgeDailyBody => 'अभी लिख लें, भूलने से पहले।';

  @override
  String get nudgeDailyTitle2 => 'आज का खर्च';

  @override
  String get nudgeDailyBody2 => 'एक छोटी-सी एंट्री आपका बजट सही रखती है।';

  @override
  String nudgeLapsedTitle(String day) {
    return '$day से कुछ नहीं लिखा';
  }

  @override
  String get nudgeLapsedBody => 'एक मिनट में पूरा कर लें: क्या खर्च किया?';

  @override
  String get nudgeLapsedTitle2 => 'आपका बजट आपको याद कर रहा है';

  @override
  String get nudgeLapsedBody2 =>
      'हफ़्ते का खर्च लिखें और देखें कि आप कहाँ खड़े हैं।';

  @override
  String get nudgeLapsedTitle3 => 'अब भी हिसाब रख रहे हैं?';

  @override
  String get nudgeLapsedBody3 =>
      'जो खर्च किया वह लिखें, या सेटिंग्स में ये रिमाइंडर बंद कर दें।';

  @override
  String get recurringEntry => 'बार-बार होने वाला पेमेंट';

  @override
  String get monthStart => 'महीना शुरू होता है';

  @override
  String monthStartDay(int day) {
    return '$day तारीख़';
  }

  @override
  String get monthStartHint =>
      'आपका महीना कब शुरू हो: कोई तारीख़, या आख़िरी कामकाजी दिन';

  @override
  String get periodDay => 'दिन';

  @override
  String get periodWeek => 'हफ़्ता';

  @override
  String get periodMonth => 'महीना';

  @override
  String get periodYear => 'साल';

  @override
  String get periodCustom => 'कस्टम';

  @override
  String get customRange => 'अपनी तारीख़ें…';

  @override
  String get kindSpending => 'खर्चे';

  @override
  String get whereItWent => 'पैसा कहाँ गया';

  @override
  String get whereItCameFrom => 'पैसा कहाँ से आया';

  @override
  String moreCategories(int count) {
    return '$count और';
  }

  @override
  String get dayByDay => 'दिन-ब-दिन';

  @override
  String get monthByMonth => 'महीना-दर-महीना';

  @override
  String get yearByYear => 'साल-दर-साल';

  @override
  String avgPerDay(String amount) {
    return 'औसत $amount रोज़';
  }

  @override
  String avgPerMonth(String amount) {
    return 'औसत $amount हर महीने';
  }

  @override
  String avgPerYear(String amount) {
    return 'औसत $amount हर साल';
  }

  @override
  String changeVs(int pct, String period) {
    return '$period के मुकाबले $pct%';
  }

  @override
  String sameAs(String period) {
    return '$period जितना';
  }

  @override
  String get periodAll => 'सभी';

  @override
  String get allTime => 'शुरू से अब तक';

  @override
  String get previousPeriod => 'पिछला';

  @override
  String get nextPeriod => 'अगला';

  @override
  String get balanceTrend => 'बैलेंस';

  @override
  String get other => 'अन्य';

  @override
  String get noActivity => 'इस अवधि में कोई लेन-देन नहीं';

  @override
  String get noActivityBody => 'कोई और अवधि चुनें या फ़िल्टर हटाएँ।';

  @override
  String get export => 'एक्सपोर्ट';

  @override
  String get exportScope => 'क्या एक्सपोर्ट करना है';

  @override
  String get exportView => 'यह व्यू';

  @override
  String get exportAll => 'सब कुछ';

  @override
  String get exportFormat => 'फ़ॉर्मैट';

  @override
  String get formatExcel => 'Excel';

  @override
  String get formatCsv => 'CSV';

  @override
  String get share => 'शेयर करें';

  @override
  String get saveToDevice => 'फ़ोन में सेव करें';

  @override
  String savedFile(String name) {
    return '$name सेव हो गई';
  }

  @override
  String get exportFailed => 'फ़ाइल नहीं बन सकी। फिर से कोशिश करें।';

  @override
  String get exportHint =>
      'Hysab Kytab जैसे कॉलम, ताकि आप कभी भी वापस इंपोर्ट कर सकें।';

  @override
  String get exportAllSubtitle => 'आपकी पूरी हिस्ट्री Excel या CSV में';

  @override
  String get eraseAll => 'सारा डेटा मिटाएँ';

  @override
  String get eraseAllHint =>
      'नए सिरे से शुरू करें, जैसे दोबारा इम्पोर्ट से पहले';

  @override
  String get eraseAllTitle => 'सारा डेटा मिटाएँ?';

  @override
  String get eraseAllMessage =>
      'इस फ़ोन से हर एंट्री, खाता, व्यक्ति, बजट और रसीद मिट जाएगी और खर्चा नए सिरे से शुरू होगा। आपकी सेटिंग्स बनी रहेंगी। अगर बाद में ज़रूरत पड़ सकती है तो पहले बैकअप लें।';

  @override
  String get eraseAllConfirm => 'सब कुछ मिटाएँ';

  @override
  String get eraseAllDone => 'सब कुछ मिटा दिया गया';

  @override
  String ofTotal(int percent) {
    return 'कुल का $percent%';
  }

  @override
  String get exportEverything => 'सब कुछ एक्सपोर्ट करें';

  @override
  String get lastBackup => 'आख़िरी बैकअप';

  @override
  String lastBackupAt(String date, String place) {
    return '$date · $place';
  }

  @override
  String get noBackupYet => 'अभी कोई बैकअप नहीं';

  @override
  String get noBackupBody =>
      'अभी बैकअप लें, ताकि फ़ोन खोने या रीसेट होने पर भी आपका रिकॉर्ड न जाए।';

  @override
  String get placeFile => 'फ़ाइल';

  @override
  String get placeDrive => 'Google Drive';

  @override
  String get placeDevice => 'यह फ़ोन';

  @override
  String get backupNow => 'अभी बैकअप लें';

  @override
  String get backupToFile => 'बैकअप फ़ाइल में सेव करें';

  @override
  String get backupToFileHint => 'कहीं भी रखें: डाउनलोड, USB ड्राइव, ईमेल';

  @override
  String get backupToDrive => 'Google Drive पर बैकअप';

  @override
  String get backupToDriveHint =>
      'आपकी अपनी Drive के “Kharcha Backups” फ़ोल्डर में';

  @override
  String get encryptBackup => 'पासफ़्रेज़ से सुरक्षित करें';

  @override
  String get encryptHint => 'AES-256। भूला हुआ पासफ़्रेज़ वापस नहीं मिल सकता।';

  @override
  String get passphrase => 'पासफ़्रेज़';

  @override
  String get passphraseHint => 'कम से कम 6 अक्षर';

  @override
  String get backupSaved => 'बैकअप सेव हो गया';

  @override
  String get backupUploaded => 'Google Drive पर बैकअप हो गया';

  @override
  String get backupFailed =>
      'बैकअप पूरा नहीं हुआ। आपका डेटा जैसा था वैसा ही है, फिर से कोशिश करें।';

  @override
  String get autoBackupSection => 'ऑटोमैटिक';

  @override
  String get autoBackup => 'हर हफ़्ते बैकअप';

  @override
  String get autoBackupHint =>
      'Google Drive जुड़ी हो तो वहाँ, और एक कॉपी इस फ़ोन पर';

  @override
  String get wifiOnly => 'सिर्फ़ वाई-फ़ाई';

  @override
  String get wifiOnlyHint => 'Drive बैकअप के लिए मोबाइल डेटा इस्तेमाल न करें';

  @override
  String get driveConnect => 'Google Drive जोड़ें';

  @override
  String get driveConnectHint => 'खर्चा सिर्फ़ अपने बनाए बैकअप देख सकता है';

  @override
  String get driveDisconnect => 'डिस्कनेक्ट करें';

  @override
  String get driveUnavailable =>
      'इस वर्ज़न में Google Drive उपलब्ध नहीं है। फ़ाइल बैकअप हर जगह काम करता है।';

  @override
  String get driveFailed =>
      'Google Drive से कनेक्ट नहीं हो सका। इंटरनेट चेक करके फिर से कोशिश करें।';

  @override
  String get restoreSection => 'रीस्टोर';

  @override
  String get restoreFromFile => 'फ़ाइल से रीस्टोर करें';

  @override
  String get restoreFromDrive => 'Google Drive से रीस्टोर करें';

  @override
  String get restoreFromDevice => 'इस फ़ोन पर रखी कॉपियाँ';

  @override
  String get restoreFromDeviceHint =>
      'हर हफ़्ते, और इंपोर्ट या रीस्टोर से पहले अपने-आप बनती हैं';

  @override
  String get noBackupsFound => 'कोई बैकअप नहीं मिला';

  @override
  String get restoreTitle => 'रीस्टोर';

  @override
  String get restoreMade => 'बना';

  @override
  String get restoreEntries => 'एंट्री';

  @override
  String get restoreDates => 'तारीख़ें';

  @override
  String get restoreApp => 'ऐप वर्ज़न';

  @override
  String get encryptedBackup => 'पासफ़्रेज़ से सुरक्षित';

  @override
  String get restoreMode => 'कैसे रीस्टोर करें';

  @override
  String get modeReplace => 'बदलें';

  @override
  String get modeReplaceHint => 'इस फ़ोन का डेटा बैकअप से बदल दिया जाएगा।';

  @override
  String get modeMerge => 'मिलाएँ';

  @override
  String get modeMergeHint =>
      'इस फ़ोन का डेटा रखें और बैकअप में से जो नहीं है वह जोड़ें। जहाँ दोनों में एक ही एंट्री हो, वहाँ नया बदलाव रहेगा।';

  @override
  String get restoreReplaceButton => 'मेरा डेटा बदलें';

  @override
  String get restoreMergeButton => 'मेरे डेटा में मिलाएँ';

  @override
  String get safetyCopyNote =>
      'पहले आपके मौजूदा डेटा की एक कॉपी इस फ़ोन पर रखी जाती है।';

  @override
  String get restoring => 'रीस्टोर हो रहा है…';

  @override
  String get restoreDone => 'रीस्टोर पूरा हुआ';

  @override
  String get restoreVerified =>
      'हर फ़ाइल का चेकसम सही निकला और डेटाबेस की जाँच भी पास हुई।';

  @override
  String restoreSummary(int accounts, int entries, int receipts) {
    return '$accounts अकाउंट · $entries एंट्री · $receipts रसीदें';
  }

  @override
  String get failNotBackup => 'यह खर्चा की बैकअप फ़ाइल नहीं है।';

  @override
  String get failNewer =>
      'यह बैकअप खर्चा के नए वर्ज़न का है। ऐप अपडेट करें, फिर से कोशिश करें।';

  @override
  String get failPassphrase => 'इस पासफ़्रेज़ से यह बैकअप नहीं खुला।';

  @override
  String get failDamaged =>
      'यह बैकअप खराब है: एक चेकसम मेल नहीं खाता। आपका डेटा जैसा था वैसा ही है।';

  @override
  String get failIntegrity =>
      'इस बैकअप का डेटाबेस खराब है। आपका डेटा जैसा था वैसा ही है।';

  @override
  String get failConflict =>
      'यह बैकअप मिलाया नहीं जा सका। आपका डेटा जैसा था वैसा ही है; इसकी जगह बदलें आज़माएँ।';

  @override
  String get importTitle => 'इंपोर्ट';

  @override
  String get importTile => 'Hysab Kytab से इंपोर्ट करें';

  @override
  String get importTileHint => 'खर्चा के एक्सपोर्ट और दूसरी CSV फ़ाइलें भी';

  @override
  String get importIntro =>
      'Hysab Kytab में More → Export → Export All खोलें, फिर वह फ़ाइल यहाँ चुनें। खर्चा के एक्सपोर्ट और दूसरे ऐप्स की CSV फ़ाइलें भी चलती हैं।';

  @override
  String get chooseFile => 'फ़ाइल चुनें';

  @override
  String get reading => 'पढ़ा जा रहा है…';

  @override
  String get importUnreadable =>
      'यह फ़ाइल पढ़ी नहीं जा सकी। Excel (.xls, .xlsx) या CSV फ़ाइल चुनें।';

  @override
  String get importEmpty => 'इस फ़ाइल में कोई एंट्री नहीं मिली।';

  @override
  String get importBackupFile =>
      'यह किसी ऐप का बैकअप (.db) है, जो इंपोर्ट नहीं हो सकता। Hysab Kytab में More → Export → Export All से Excel फ़ाइल बनाएँ, फिर वह फ़ाइल यहाँ चुनें।';

  @override
  String get importEncrypted =>
      'यह फ़ाइल पासवर्ड से सुरक्षित है। इसे Excel या Google Sheets में खोलें, बिना पासवर्ड के एक कॉपी सेव करें, फिर वह कॉपी यहाँ चुनें।';

  @override
  String get mapColumns => 'कॉलम मिलाएँ';

  @override
  String get mapColumnsHint =>
      'खर्चा को बताएँ कि किस कॉलम में क्या है। टाइप वाला कॉलम न हो, तो माइनस वाली रकम खर्च मानी जाएगी।';

  @override
  String get colAmount => 'रकम';

  @override
  String get colType => 'टाइप';

  @override
  String get notInFile => 'फ़ाइल में नहीं';

  @override
  String get dateOrder => 'तारीख़ का क्रम';

  @override
  String get defaultAccount => 'बिना अकाउंट वाली पंक्तियों का अकाउंट';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get importReady => 'इंपोर्ट के लिए तैयार';

  @override
  String importNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नई एंट्री',
      one: '1 नई एंट्री',
      zero: 'कोई नई एंट्री नहीं',
    );
    return '$_temp0';
  }

  @override
  String importAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पहले से मौजूद',
      one: '1 पहले से मौजूद',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पंक्तियाँ देख लें',
      one: '1 पंक्ति देख लें',
    );
    return '$_temp0';
  }

  @override
  String warnUnreadable(int row) {
    return 'पंक्ति $row: तारीख़ या रकम पढ़ी नहीं जा सकी, इसलिए छोड़ दी गई';
  }

  @override
  String warnUnpaired(int row, String account) {
    return 'पंक्ति $row: बिना जोड़ी वाला ट्रांसफ़र, $account पर एडजस्टमेंट के रूप में रखा गया';
  }

  @override
  String warnZeroAmount(int row) {
    return 'पंक्ति $row: रकम 0 है, इसलिए छोड़ दी गई';
  }

  @override
  String warnNoAccount(int row, String account) {
    return 'पंक्ति $row: अकाउंट का नाम नहीं, इसलिए $account में रखी गई';
  }

  @override
  String warnNoDate(int row, String tag) {
    return 'पंक्ति $row: फ़ाइल में तारीख़ नहीं, इसलिए ऊपर वाली पंक्ति के दिन रखी गई, टैग $tag';
  }

  @override
  String get tagDateMissing => 'तारीख़ नहीं';

  @override
  String get namesTitle => 'अकाउंट और लोग';

  @override
  String get namesHint =>
      'Hysab Kytab लोगों को अकाउंट की तरह रखता है। जो व्यक्ति है उसे चुनें, उसके ट्रांसफ़र उधार बन जाएँगे।';

  @override
  String get roleAccount => 'अकाउंट';

  @override
  String get rolePerson => 'व्यक्ति';

  @override
  String get nameExisting => 'पहले से खर्चा में';

  @override
  String nameEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री',
      one: '1 एंट्री',
      zero: 'सिर्फ़ शुरुआती बैलेंस',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'इंपोर्ट करें';

  @override
  String get importing => 'इंपोर्ट हो रहा है…';

  @override
  String get importDone => 'इंपोर्ट पूरा हुआ';

  @override
  String get reportImported => 'इंपोर्ट हुए';

  @override
  String get reportDuplicates => 'पहले से मौजूद';

  @override
  String get reportSkipped => 'इंपोर्ट नहीं हुए';

  @override
  String get reportAccounts => 'नए अकाउंट';

  @override
  String get reportPeople => 'नए लोग';

  @override
  String get reportCategories => 'नई कैटेगरी';

  @override
  String skipBetweenPeople(int row) {
    return 'पंक्ति $row: दो लोगों के बीच का ट्रांसफ़र इंपोर्ट नहीं हुआ';
  }

  @override
  String skipPersonAdjustment(int row) {
    return 'पंक्ति $row: किसी व्यक्ति पर बिना जोड़ी वाला ट्रांसफ़र इंपोर्ट नहीं हुआ';
  }

  @override
  String skipSameAccount(int row) {
    return 'पंक्ति $row: एक अकाउंट से उसी अकाउंट में ट्रांसफ़र इंपोर्ट नहीं हुआ';
  }

  @override
  String get importNothingNew => 'इस फ़ाइल का सब कुछ पहले से खर्चा में है।';

  @override
  String get importFailed =>
      'इंपोर्ट पूरा नहीं हुआ। कुछ नहीं बदला, फिर से कोशिश करें।';

  @override
  String get backupNudgeTitle => 'अपने डेटा का बैकअप लें';

  @override
  String get backupNudgeNever => 'आपने अभी तक बैकअप नहीं लिया है।';

  @override
  String backupNudgeDays(int days) {
    return 'आख़िरी बैकअप $days दिन पहले।';
  }

  @override
  String get integrityTitle => 'आपके डेटा पर ध्यान देने की ज़रूरत है';

  @override
  String get integrityBody =>
      'सुरक्षा जाँच में खराबी मिली। सावधानी के लिए बैकअप से रीस्टोर करें।';

  @override
  String get monthStartLastWorking => 'आख़िरी कामकाजी दिन';

  @override
  String get haptics => 'हल्का वाइब्रेशन';

  @override
  String get hapticsHint => 'चुनने, सेव या डिलीट करने पर हल्का-सा वाइब्रेशन';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get appLockHint => 'खर्चा खोलने के लिए पिन, फ़िंगरप्रिंट या चेहरा';

  @override
  String get on => 'चालू';

  @override
  String get off => 'बंद';

  @override
  String get turnOnLock => 'ऐप लॉक चालू करें';

  @override
  String get choosePin => '4 अंकों का पिन चुनें';

  @override
  String get confirmPin => 'फिर से डालें';

  @override
  String get pinMismatch => 'दोनों मेल नहीं खाए। फिर से कोशिश करें।';

  @override
  String get enterPin => 'अपना पिन डालें';

  @override
  String get currentPin => 'अपना मौजूदा पिन डालें';

  @override
  String get wrongPin => 'गलत पिन';

  @override
  String pinPaused(String time) {
    return 'बहुत ज़्यादा कोशिशें। $time बाद फिर से कोशिश करें।';
  }

  @override
  String get forgotPin => 'पिन भूल गए?';

  @override
  String get forgotPinReason =>
      'खर्चा का लॉक बंद करने के लिए पुष्टि करें कि यह आप ही हैं';

  @override
  String get lockTurnedOff =>
      'ऐप लॉक बंद है। नया पिन “और” → “ऐप लॉक” में सेट कर सकते हैं।';

  @override
  String get unlockReason => 'खर्चा अनलॉक करें';

  @override
  String get useBiometrics => 'फ़िंगरप्रिंट या चेहरा';

  @override
  String get useBiometricsHint => 'पिन डाले बिना अनलॉक करें';

  @override
  String get changePin => 'पिन बदलें';

  @override
  String get turnOffLock => 'ऐप लॉक बंद करें';

  @override
  String get lockAfter => 'कब लॉक हो';

  @override
  String get lockAfterHint => 'खर्चा कितनी देर बैकग्राउंड में रह सकता है';

  @override
  String get lockImmediately => 'तुरंत';

  @override
  String lockSeconds(int n) {
    return '$n सेकंड';
  }

  @override
  String lockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मिनट',
      one: '1 मिनट',
    );
    return '$_temp0';
  }

  @override
  String get lockIsOn => 'ऐप लॉक चालू है';

  @override
  String get pinChanged => 'पिन बदल गया';

  @override
  String get welcomeTitle => 'जानें आपका पैसा कहाँ जाता है';

  @override
  String get welcomeBody =>
      'सेकंडों में खर्च लिखें। कुल हिसाब, बजट और रिपोर्ट खर्चा संभालता है।';

  @override
  String get promiseOffline => 'ऑफ़लाइन चलता है। कभी साइन-अप नहीं।';

  @override
  String get promiseBackup =>
      'बैकअप आपके फ़ोन में या आपकी अपनी Google Drive में';

  @override
  String get promisePayday => 'बजट जो आपकी सैलरी की तारीख़ के साथ चलें';

  @override
  String get promiseFree => 'मुफ़्त, और कभी कोई विज्ञापन नहीं';

  @override
  String get setupTitle => 'इसे अपना बनाएँ';

  @override
  String get setupBody => 'ये सब आप बाद में कभी भी “और” में बदल सकते हैं।';

  @override
  String get country => 'देश';

  @override
  String get countryHint =>
      'अकाउंट जोड़ते समय आपके देश के बैंक और वॉलेट दिखाता है';

  @override
  String get countryOther => 'अन्य / अंतरराष्ट्रीय';

  @override
  String get banksIn => 'बैंक और वॉलेट:';

  @override
  String get mostUsedFirst => 'ज़्यादा इस्तेमाल वाले पहले';

  @override
  String get mostUsedFirstOn =>
      'जो अकाउंट आप सबसे ज़्यादा इस्तेमाल करते हैं वे पहले, होम पर भी';

  @override
  String get categoriesMostUsedOn =>
      'एंट्री जोड़ते समय सबसे ज़्यादा इस्तेमाल होने वाली कैटेगरी पहले';

  @override
  String get mostUsedFirstOff => 'आपका अपना क्रम: हैंडल खींचकर क्रम बदलें';

  @override
  String get yourOrder => 'आपका क्रम';

  @override
  String get toPay => 'चुकाना है';

  @override
  String get toPayEmptyTitle => 'कुछ चुकाना बाकी नहीं';

  @override
  String get toPayEmptyBody =>
      'जो अभी चुकाना है, जैसे दान, कोई बिल या वादा किए हुए पैसे, यहाँ लिखें ताकि भूल न जाएँ।';

  @override
  String get toPayAllDone => 'सब चुका दिया। लिस्ट खाली है।';

  @override
  String get addToPay => 'चुकाने वाली चीज़ जोड़ें';

  @override
  String get editToPay => 'चुकाना है';

  @override
  String get toPayWhat => 'किसके लिए';

  @override
  String get toPayWhatHint => 'दान, स्कूल फ़ीस, अली के लिए तोहफ़ा…';

  @override
  String get toPayWhatRequired => 'बताएँ कि यह किसके लिए है';

  @override
  String get amountLabel => 'रकम';

  @override
  String get noDueDate => 'कोई तारीख़ नहीं';

  @override
  String get dueToday => 'आज चुकाना है';

  @override
  String dueOn(String date) {
    return '$date तक चुकाना है';
  }

  @override
  String overdueSince(String date) {
    return '$date से बाकी';
  }

  @override
  String get categoryLater => 'कैटेगरी (वैकल्पिक)';

  @override
  String get stillToPay => 'अभी चुकाना है';

  @override
  String get pay => 'चुकाएँ';

  @override
  String get paid => 'चुका दिया';

  @override
  String paidOn(String date) {
    return '$date को चुकाया';
  }

  @override
  String get markPaidNoEntry => 'एंट्री जोड़े बिना चुकाया हुआ मार्क करें';

  @override
  String get toPayMarkedPaid => 'चुकाया हुआ मार्क किया';

  @override
  String get markNotPaid => 'वापस लिस्ट में';

  @override
  String get markNotPaidHint =>
      'इसकी एंट्री रहेगी; ज़रूरत हो तो उसे अलग से डिलीट करें';

  @override
  String get deleteToPayTitle => 'इसे डिलीट करें?';

  @override
  String get deleteToPayBody =>
      'यह आपकी “चुकाना है” लिस्ट से हट जाएगा। इसके लिए पहले से लिखी एंट्री बनी रहेगी।';

  @override
  String get homeCurrency => 'करेंसी';

  @override
  String get homeCurrencyHint => 'कुल रकम और नए अकाउंट के लिए';

  @override
  String get extrasTitle => 'कुछ और चीज़ें';

  @override
  String get extrasBody => 'दोनों वैकल्पिक हैं।';

  @override
  String get extrasImport => 'Hysab Kytab से आ रहे हैं?';

  @override
  String get extrasImportHint => 'अपना पुराना रिकॉर्ड एक बार में ले आएँ';

  @override
  String get extrasLock => 'खर्चा को पिन से लॉक करें';

  @override
  String get extrasLockHint => 'या फ़िंगरप्रिंट या चेहरे से';

  @override
  String get howToUse => 'खर्चा कैसे इस्तेमाल करें';

  @override
  String tourProgress(int step, int total) {
    return '$total में से $step';
  }

  @override
  String get tourAddTitle => 'एंट्री जोड़ें';

  @override
  String get tourAddBody =>
      '+ दबाकर खर्च या कमाई, अपने अकाउंट के बीच ट्रांसफ़र, या दिया और वापस मिला उधार लिखें।';

  @override
  String get tourSummaryTitle => 'आपका महीना एक नज़र में';

  @override
  String get tourSummaryBody =>
      'आपके पास कितना है, और इस महीने कितना आया और गया। किसी रकम पर टैप करके उसकी डिटेल देखें।';

  @override
  String get tourEyeTitle => 'रकम छिपाएँ या दिखाएँ';

  @override
  String get tourEyeBody =>
      'आँख वाला बटन दबाकर आसपास के लोगों से बैलेंस छिपाएँ। हमेशा छिपे हुए बैलेंस के साथ खोलने के लिए “और” में “बैलेंस छिपाएँ” चालू करें।';

  @override
  String get tourAccountsTitle => 'आपके अकाउंट';

  @override
  String get tourAccountsBody =>
      'कैश, बैंक और वॉलेट, अपने बैलेंस के साथ। नया जोड़ने या बदलने के लिए “अकाउंट” दबाएँ।';

  @override
  String get tourTransactionsBody =>
      'एक बार में एक महीना, नए पहले। तीर दूसरे महीनों पर ले जाते हैं; चिप्स से छाँटें या खोजें। किसी एंट्री को दाएँ खिसकाकर एडिट करें, बाएँ खिसकाकर डिलीट करें।';

  @override
  String get tourReportsBody =>
      'आपका पैसा कहाँ जाता है, किसी भी महीने, साल या चुनी हुई तारीख़ों के चार्ट।';

  @override
  String get tourMoreBody =>
      'बजट, लोग (उधार), बैकअप और सेटिंग्स। यह टूर यहाँ से कभी भी दोबारा देखें।';

  @override
  String get skip => 'छोड़ें';

  @override
  String get next => 'आगे';

  @override
  String get startUsing => 'खर्चा शुरू करें';

  @override
  String get categories => 'कैटेगरी';

  @override
  String get addCategory => 'कैटेगरी जोड़ें';

  @override
  String get editCategory => 'कैटेगरी एडिट करें';

  @override
  String get categoryName => 'नाम';

  @override
  String get categoryIcon => 'आइकन';

  @override
  String get categoryArchived => 'कैटेगरी आर्काइव हो गई';

  @override
  String duplicateCategoryName(String name) {
    return '$name नाम की कैटेगरी पहले से है';
  }

  @override
  String get noCategories => 'यहाँ अभी कोई कैटेगरी नहीं';

  @override
  String get about => 'जानकारी';

  @override
  String version(String version) {
    return 'वर्ज़न $version';
  }

  @override
  String get noAds =>
      'कभी विज्ञापन नहीं। आपका डेटा आपके फ़ोन पर ही रहता है, जब तक आप खुद बैकअप न लें।';

  @override
  String get logosNotice =>
      'बैंक और वॉलेट के लोगो उनके मालिकों के हैं और सिर्फ़ आपके खाते आसानी से ढूँढने के लिए दिखाए जाते हैं। खर्चा का इनमें से किसी से कोई संबंध नहीं है। अगर आप इनमें से किसी का प्रतिनिधित्व करते हैं और उसका लोगो हटवाना चाहते हैं, तो हमसे संपर्क करें, हम उसे हटा देंगे।';

  @override
  String get whatsNew => 'नया क्या है';

  @override
  String get contactUs => 'संपर्क करें';

  @override
  String get contactUsHint => 'हमें ईमेल करें, साथ में एक छोटी तकनीकी रिपोर्ट';

  @override
  String get copyDiagnostics => 'डायग्नोस्टिक्स कॉपी करें';

  @override
  String get diagnosticsCopied =>
      'डायग्नोस्टिक्स कॉपी हो गए। इन्हें अपने मैसेज में पेस्ट करें।';

  @override
  String get supportSubject => 'खर्चा सपोर्ट';

  @override
  String get hideBalancesHint => 'ऐप हमेशा कुल रकम और बैलेंस छिपाकर खोलें';

  @override
  String get copyDiagnosticsHint =>
      'एक छोटी तकनीकी रिपोर्ट, हमें मैसेज में पेस्ट करने के लिए';

  @override
  String get noAccounts =>
      'अभी कोई अकाउंट नहीं। लिखना शुरू करने के लिए एक जोड़ें।';

  @override
  String get bioFaceId => 'Face ID';

  @override
  String get bioTouchId => 'Touch ID';

  @override
  String get bioFace => 'फ़ेस अनलॉक';

  @override
  String get bioFingerprint => 'फ़िंगरप्रिंट';

  @override
  String offerBiometricTitle(String name) {
    return '$name से अनलॉक करें?';
  }

  @override
  String get offerBiometricBody =>
      'पिन डालने से तेज़। आपका पिन भी काम करता रहेगा।';

  @override
  String useBiometricNamed(String name) {
    return '$name इस्तेमाल करें';
  }

  @override
  String get notNow => 'अभी नहीं';

  @override
  String enableBiometricReason(String name) {
    return 'खर्चा के लिए $name चालू करने की पुष्टि करें';
  }

  @override
  String get privacyPolicy => 'प्राइवेसी पॉलिसी';

  @override
  String get privacyPolicyHint => 'खर्चा क्या सेव करता है, और कहाँ';

  @override
  String get showBalancesReason => 'अपने बैलेंस दिखाएँ';

  @override
  String get deleteEntryTitle => 'यह एंट्री डिलीट करें?';

  @override
  String get deleteEntryBody =>
      'यह आपके बैलेंस और रिपोर्ट से हट जाएगी। तुरंत बाद वापस ला सकते हैं।';

  @override
  String get searchPeople => 'लोग खोजें';

  @override
  String get sortLargest => 'सबसे बड़ी रकम पहले';

  @override
  String get sortSmallest => 'सबसे छोटी रकम पहले';

  @override
  String get sortName => 'नाम के हिसाब से';

  @override
  String get sortBy => 'क्रम';

  @override
  String get nobodyOwesYou => 'अभी आपको किसी से कुछ नहीं लेना।';

  @override
  String get youOweNobody => 'अभी आपको किसी को कुछ नहीं देना।';

  @override
  String get noneSettled => 'अभी किसी का हिसाब बराबर नहीं हुआ।';

  @override
  String noPeopleMatch(String query) {
    return '“$query” से कोई नहीं मिला';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
    );
    return '$_temp0';
  }

  @override
  String get split => 'बाँटें';

  @override
  String get splitWith => 'किसके साथ बाँटें';

  @override
  String splitTitle(String amount) {
    return '$amount बाँटें';
  }

  @override
  String get splitHint =>
      'आपका हिस्सा खर्च के रूप में सेव होगा, और हर व्यक्ति का हिस्सा आपके दिए उधार के रूप में।';

  @override
  String get splitYou => 'आप';

  @override
  String get splitEqually => 'बराबर बाँटें';

  @override
  String splitLeft(String amount) {
    return 'अभी $amount बाँटना बाकी है';
  }

  @override
  String splitOver(String amount) {
    return 'बिल से $amount ज़्यादा';
  }

  @override
  String splitAddsUp(String amount) {
    return 'कुल $amount पूरा';
  }

  @override
  String get saveSplit => 'बँटवारा सेव करें';

  @override
  String settleAmount(String amount) {
    return '$amount का हिसाब बराबर करें';
  }

  @override
  String get theyPaidBack => 'उन्होंने लौटा दिए';

  @override
  String get theyPaidBackHint => 'मिले हुए पैसे लिखें, अपने किसी अकाउंट में';

  @override
  String get iPaidBack => 'मैंने लौटा दिए';

  @override
  String get iPaidBackHint => 'दिए हुए पैसे लिखें, अपने किसी अकाउंट से';

  @override
  String get writeItOff => 'माफ़ कर दें';

  @override
  String get writeItOffHint =>
      'ये पैसे वापस नहीं आएँगे। किसी अकाउंट में बदलाव नहीं।';

  @override
  String get theyLetItGo => 'उन्होंने माफ़ कर दिए';

  @override
  String get theyLetItGoHint =>
      'अब आपको ये नहीं देने। किसी अकाउंट में बदलाव नहीं।';

  @override
  String get writeOff => 'माफ़ करें';

  @override
  String writeOffBody(String name) {
    return '$name ये पैसे वापस नहीं करेंगे।';
  }

  @override
  String forgiveBody(String name) {
    return '$name ने ये पैसे माफ़ कर दिए। अब आपको ये नहीं देने।';
  }

  @override
  String get writeOffWhole => 'पूरी रकम। कुछ हिस्से के लिए कम करें।';

  @override
  String writeOffTooMuch(String amount) {
    return 'ज़्यादा से ज़्यादा $amount';
  }

  @override
  String writeOffNoAccounts(String name) {
    return 'आपके अकाउंट में कोई बदलाव नहीं होगा। इससे सिर्फ़ $name का बकाया बंद होगा, और यह खर्च में नहीं गिना जाएगा।';
  }

  @override
  String get forgiveNoAccounts =>
      'आपके अकाउंट में कोई बदलाव नहीं होगा। यह आमदनी में नहीं गिना जाएगा।';

  @override
  String writeOffAction(String amount) {
    return '$amount माफ़ करें';
  }

  @override
  String forgiveAction(String amount) {
    return '$amount माफ़ हुए, दर्ज करें';
  }

  @override
  String get writtenOff => 'माफ़ किए';

  @override
  String get forgiven => 'उन्होंने माफ़ किए';

  @override
  String get writeOffDeleted => 'माफ़ी हटा दी गई';

  @override
  String get forgivenToYou => 'आपको माफ़ हुए';

  @override
  String get updateTitle => 'खर्चा अपडेट करने का समय';

  @override
  String get updateBody =>
      'यह वर्ज़न अब काम नहीं करेगा। खर्चा इस्तेमाल करते रहने के लिए अपडेट करें; आपका सारा रिकॉर्ड आपके फ़ोन पर ही रहेगा।';

  @override
  String get updateNow => 'अपडेट करें';

  @override
  String get shareApp => 'खर्चा शेयर करें';

  @override
  String get shareAppHint => 'किसी दोस्त को बताएँ';

  @override
  String shareAppText(String link) {
    return 'मेरे सारे खर्चों का हिसाब खर्चा में रहता है। यह मुफ़्त है, बिना इंटरनेट के चलता है और इसमें विज्ञापन नहीं हैं: $link';
  }

  @override
  String get rateApp => 'खर्चा को रेटिंग दें';

  @override
  String get rateAppHint => 'Google Play पर';

  @override
  String get moreApps => 'हमारे और ऐप';

  @override
  String get ratingTitle => 'Google Play पर खर्चा को रेटिंग दें?';

  @override
  String get ratingBody =>
      'आपकी रेटिंग से दूसरों को यह ऐप ढूँढने में मदद मिलती है। बस कुछ सेकंड लगेंगे।';

  @override
  String get ratingRate => 'रेटिंग दें';

  @override
  String get ratingLater => 'अभी नहीं';

  @override
  String get chooseMonth => 'महीना चुनें';

  @override
  String get moneyIn => 'आया';

  @override
  String get moneyOut => 'गया';

  @override
  String get accountBalance => 'बैलेंस';

  @override
  String get moneyInThisMonth => 'इस महीने आया';

  @override
  String budgetOf(String amount) {
    return 'बजट $amount';
  }

  @override
  String get noBudgetYet => 'इस महीने का बजट नहीं';

  @override
  String get noOverallBudget => 'कुल बजट नहीं';

  @override
  String leftThisMonth(String amount) {
    return 'इस महीने $amount बाकी';
  }

  @override
  String overThisMonth(String amount) {
    return 'इस महीने $amount ज़्यादा';
  }

  @override
  String openedAt(String amount) {
    return 'महीने की शुरुआत $amount';
  }

  @override
  String get backToThisMonth => 'इस महीने पर लौटें';

  @override
  String toPayDue(String title, String date) {
    return '$title, $date तक';
  }

  @override
  String toPayWasDue(String title, String date) {
    return '$title, $date को था';
  }

  @override
  String moreToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count और',
      one: '+1 और',
    );
    return '$_temp0';
  }

  @override
  String toPayTotal(String amount) {
    return '$amount चुकाना है';
  }

  @override
  String get sortNewest => 'नए पहले';

  @override
  String get sortOldest => 'पुराने पहले';

  @override
  String get sortShortNewest => 'नए';

  @override
  String get sortShortOldest => 'पुराने';

  @override
  String get sortShortLargest => 'बड़ी रकम';

  @override
  String get sortShortSmallest => 'छोटी रकम';

  @override
  String get splitCategories => 'कैटेगरी में बाँटें';

  @override
  String get addCategoryLine => 'कैटेगरी जोड़ें';

  @override
  String leftToAssign(String amount) {
    return '$amount अभी बाकी';
  }

  @override
  String overTotal(String amount) {
    return 'कुल से $amount ज़्यादा';
  }

  @override
  String get problemSplit => 'हिस्सों का जोड़ कुल रकम के बराबर होना चाहिए';

  @override
  String get toPersonLink => 'यह अकाउंट नहीं, एक व्यक्ति है';

  @override
  String get toAccountLink => 'यह व्यक्ति नहीं, एक अकाउंट है';

  @override
  String moveToPeople(String name) {
    return '$name को “लोग” में ले जाएँ';
  }

  @override
  String moveToAccounts(String name) {
    return '$name को “अकाउंट” में ले जाएँ';
  }

  @override
  String moveToPeopleIntro(String name) {
    return '$name अकाउंट से हटकर लोगों में आ जाएगा। इसकी एंट्री उधार बन जाएँगी:';
  }

  @override
  String moveToPeopleJoins(String name) {
    return '$name अकाउंट से हटकर लोगों में पहले से मौजूद $name के साथ मिल जाएगा। इसकी एंट्री उधार बन जाएँगी:';
  }

  @override
  String moveToAccountsIntro(String name) {
    return '$name लोगों से हटकर एक अकाउंट बन जाएगा। उनके उधार ट्रांसफ़र बन जाएँगे:';
  }

  @override
  String convertTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ट्रांसफ़र',
      one: '1 ट्रांसफ़र',
    );
    return '$_temp0';
  }

  @override
  String convertLoansWith(String name) {
    return '$name के साथ उधार';
  }

  @override
  String get convertStarting => 'शुरुआती बैलेंस';

  @override
  String convertStartingOf(String name) {
    return '$name का शुरुआती बैलेंस';
  }

  @override
  String get convertStartingAccount => 'अकाउंट का शुरुआती बैलेंस';

  @override
  String convertPaidByCount(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जो $name ने दिए',
      one: '1 जो $name ने दिया',
    );
    return '$_temp0';
  }

  @override
  String get convertBorrowedSpent => 'उधार लिया, फिर खर्च किया';

  @override
  String convertCorrectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सुधार',
      one: '1 सुधार',
    );
    return '$_temp0';
  }

  @override
  String get convertWriteOffs => 'माफ़ की गई रकम';

  @override
  String convertLoansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count उधार',
      one: '1 उधार',
    );
    return '$_temp0';
  }

  @override
  String convertTransfersWith(String name) {
    return '$name के साथ ट्रांसफ़र';
  }

  @override
  String convertWriteOffsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count माफ़ की गईं',
      one: '1 माफ़ की गई',
    );
    return '$_temp0';
  }

  @override
  String get convertCorrections => 'बैलेंस के सुधार';

  @override
  String convertThroughTitle(String name) {
    return '$name ने आपके लिए जो दिया, वह किस अकाउंट में दर्ज हो:';
  }

  @override
  String convertThroughHint(String account) {
    return '$account का बैलेंस नहीं बदलेगा: हर रकम पहले उधार आती है, फिर खर्च होती है।';
  }

  @override
  String get convertAccountType => 'अकाउंट का टाइप';

  @override
  String get convertAfter => 'बाद में';

  @override
  String personOwesYou(String name, String amount) {
    return '$name से आपको $amount मिलने हैं';
  }

  @override
  String youOwePerson(String name, String amount) {
    return 'आपको $name को $amount देने हैं';
  }

  @override
  String personSettled(String name) {
    return '$name का हिसाब बराबर है';
  }

  @override
  String get convertBackupNote =>
      'पहले इस फ़ोन पर बैकअप सेव होगा। पहले जैसा करने के लिए उसे रीस्टोर करें।';

  @override
  String convertBlockedRepeating(String name) {
    return 'बार-बार होने वाली एंट्री $name इस्तेमाल करती हैं। पहले उन्हें बदलें या रोकें: “और” → “बार-बार वाले”।';
  }

  @override
  String convertBlockedCurrencies(String name) {
    return '$name की रकमें एक से ज़्यादा करेंसी में हैं, इसलिए यह नहीं हो सकता।';
  }

  @override
  String convertBlockedNoThrough(String currency, String name) {
    return '$name के पेमेंट दर्ज करने के लिए कोई और $currency अकाउंट नहीं है। पहले एक जोड़ें।';
  }

  @override
  String convertBlockedName(String name) {
    return '$name नाम का अकाउंट पहले से है। पहले किसी एक का नाम बदलें।';
  }

  @override
  String convertDonePerson(String name) {
    return '$name अब लोगों में है';
  }

  @override
  String convertDoneAccount(String name) {
    return '$name अब एक अकाउंट है';
  }

  @override
  String get convertFailed => 'ले जाया नहीं जा सका। कुछ नहीं बदला।';

  @override
  String get betweenPeople => 'लोगों के बीच';

  @override
  String get transferChoose => 'अकाउंट या व्यक्ति';

  @override
  String transferOwesYou(String amount) {
    return 'आपको $amount मिलने हैं';
  }

  @override
  String transferYouOwe(String amount) {
    return 'आपको $amount देने हैं';
  }

  @override
  String transferLoanReceived(String person, String amount, String account) {
    return 'उधार के रूप में सेव: $person ने आपको $amount $account में दिए';
  }

  @override
  String transferLoanGiven(String person, String amount, String account) {
    return 'उधार के रूप में सेव: आपने $person को $amount $account से दिए';
  }

  @override
  String get swap => 'बदलें';

  @override
  String get recordedThrough => 'किस अकाउंट में दर्ज';

  @override
  String throughUnchanged(String account) {
    return '$account में दर्ज; इसका बैलेंस नहीं बदलता।';
  }

  @override
  String paidForYou(String from, String to) {
    return '$from ने आपकी तरफ़ से $to को दिए';
  }

  @override
  String paidForYouAmount(String from, String to, String amount) {
    return '$from ने आपकी तरफ़ से $to को $amount दिए';
  }

  @override
  String owesYouAmount(String amount) {
    return 'आपको $amount मिलने हैं';
  }

  @override
  String youOweAmount(String amount) {
    return 'आपको $amount देने हैं';
  }

  @override
  String get problemSamePerson => 'दो अलग-अलग लोग चुनें';

  @override
  String paidForMe(String name) {
    return 'मेरी तरफ़ से $name को दिए';
  }

  @override
  String paidByForMe(String name) {
    return '$name ने मेरी तरफ़ से दिए';
  }

  @override
  String deletePeopleTransferBody(String from, String to) {
    return 'दोनों तरफ़ से डिलीट होगा: $from का $to को देना।';
  }

  @override
  String splitPart(int index, int count) {
    return '$count में से $index';
  }

  @override
  String splitAcross(int count) {
    return '$count कैटेगरी में बँटा हुआ';
  }

  @override
  String get deleteSplitTitle => 'पूरा बँटवारा डिलीट करें?';

  @override
  String deleteSplitBody(int count) {
    return 'इस एंट्री के सभी $count हिस्से डिलीट हो जाएँगे। आप इसे वापस ला सकते हैं।';
  }

  @override
  String get splitIncomplete => 'हर लाइन में कैटेगरी और रकम चाहिए';

  @override
  String get updateAvailableTitle => 'नया वर्ज़न तैयार है';

  @override
  String get updateAvailableBody =>
      'नए सुधारों और फ़ीचर्स के लिए खर्चा अपडेट करें। आप ऐप इस्तेमाल करते रहें, यह साथ-साथ डाउनलोड होगा।';

  @override
  String get updateDownloaded => 'अपडेट डाउनलोड हो गया';

  @override
  String get restart => 'रीस्टार्ट करें';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get languageBengali => 'বাংলা';

  @override
  String get shareReport => 'रिपोर्ट शेयर करें';

  @override
  String shareReportHint(String name) {
    return '$name के साथ आपके पूरे हिसाब की PDF';
  }

  @override
  String get reportPeriod => 'अवधि';

  @override
  String get reportThisWeek => 'यह हफ़्ता';

  @override
  String get reportThisMonth => 'यह महीना';

  @override
  String get reportLastMonth => 'पिछला महीना';

  @override
  String get reportLast3Months => 'पिछले 3 महीने';

  @override
  String get reportThisYear => 'यह साल';

  @override
  String get reportFrom => 'से';

  @override
  String get reportTo => 'तक';

  @override
  String get reportYourName => 'रिपोर्ट पर आपका नाम (वैकल्पिक)';

  @override
  String reportEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री',
      one: '1 एंट्री',
      zero: 'कोई एंट्री नहीं',
    );
    return '$_temp0';
  }

  @override
  String get sharePdf => 'PDF शेयर करें';

  @override
  String get pdfStatement => 'हिसाब का ब्योरा';

  @override
  String pdfMadeOn(String date) {
    return '$date को बनाया गया';
  }

  @override
  String pdfBetween(String me, String name) {
    return '$me और $name के बीच';
  }

  @override
  String get pdfBroughtForward => 'पिछला बकाया';

  @override
  String pdfGivenTo(String name) {
    return '$name को दिए';
  }

  @override
  String pdfReceivedFrom(String name) {
    return '$name से मिले';
  }

  @override
  String get pdfDetails => 'विवरण';

  @override
  String get pdfGiven => 'दिए';

  @override
  String get pdfReceived => 'मिले';

  @override
  String get pdfBalance => 'बकाया';

  @override
  String pdfOwesYou(String name) {
    return '$name से आपको मिलने हैं';
  }

  @override
  String pdfOwesMe(String name, String me) {
    return '$name से $me को मिलने हैं';
  }

  @override
  String pdfYouOwe(String name) {
    return 'आपको $name को देने हैं';
  }

  @override
  String pdfMeOwes(String me, String name) {
    return '$name के $me पर बाकी हैं';
  }

  @override
  String get pdfMadeWith => 'खर्चा ऐप से बनाया गया';

  @override
  String get pdfPitch =>
      'खर्च और उधार का मुफ़्त ऐप। Google Play से डाउनलोड करें।';

  @override
  String get pdfScan => 'खर्चा डाउनलोड करने के लिए स्कैन करें';

  @override
  String pdfPage(int page, int total) {
    return 'पेज $page / $total';
  }

  @override
  String shareAccountHint(String name) {
    return '$name के हिसाब की PDF';
  }

  @override
  String get pdfAccountStatement => 'अकाउंट का ब्योरा';

  @override
  String get pdfMoneyIn => 'आया पैसा';

  @override
  String get pdfMoneyOut => 'गया पैसा';

  @override
  String get closingBalance => 'अंतिम बैलेंस';

  @override
  String reportBalance(String amount) {
    return 'बैलेंस $amount';
  }

  @override
  String get sendFeedback => 'फ़ीडबैक भेजें';

  @override
  String get sendFeedbackHint => 'सुझाव, समस्याएँ, फ़रमाइशें';

  @override
  String get feedbackIntro => 'सुझाव, समस्याएँ, कुछ भी। हम हर संदेश पढ़ते हैं।';

  @override
  String get feedbackIdea => 'सुझाव';

  @override
  String get feedbackProblem => 'समस्या';

  @override
  String get feedbackMessageHint => 'खर्चा को और बेहतर क्या बनाएगा?';

  @override
  String get feedbackContact =>
      'ईमेल या WhatsApp, अगर आप जवाब चाहते हैं (वैकल्पिक)';

  @override
  String get feedbackWhatsSent =>
      'ऐप वर्ज़न और फ़ोन के सिस्टम वर्ज़न के साथ भेजा जाता है, और कुछ नहीं।';

  @override
  String get feedbackSend => 'भेजें';

  @override
  String get feedbackEmail => 'इसके बजाय ईमेल करें';

  @override
  String get feedbackThanks =>
      'धन्यवाद! हमारा जवाब और → आपके संदेश में दिखेगा।';

  @override
  String get feedbackQueued => 'सेव हो गया। इंटरनेट आने पर भेज दिया जाएगा।';

  @override
  String get feedbackFailed =>
      'भेजा नहीं जा सका। फिर कोशिश करें, या ईमेल करें।';

  @override
  String get feedbackTooMany =>
      'आप पहले ही कुछ संदेश भेज चुके हैं। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get feedbackDuplicate => 'आप यह संदेश पहले ही भेज चुके हैं।';

  @override
  String get yourMessages => 'आपके संदेश';

  @override
  String get yourMessagesHint => 'खर्चा टीम के जवाब';

  @override
  String get yourMessagesNew => 'टीम ने जवाब दिया';

  @override
  String get kharchaTeam => 'खर्चा टीम';

  @override
  String get teamReplied => 'खर्चा टीम ने जवाब दिया';

  @override
  String get messageUpdated => 'आपके संदेश पर नई जानकारी है';

  @override
  String get openMessages => 'खोलें';

  @override
  String get messageYou => 'आप';

  @override
  String get stepSent => 'भेजा गया';

  @override
  String get stepSeen => 'देखा गया';

  @override
  String get stepReplied => 'जवाब दिया';

  @override
  String get stepFixed => 'ठीक हुआ';

  @override
  String get stepAdded => 'जोड़ा गया';

  @override
  String get stepDone => 'हो गया';

  @override
  String get stepClosed => 'बंद';

  @override
  String get replyAction => 'जवाब दें';

  @override
  String get replyHint => 'जवाब लिखें…';

  @override
  String get replyFull =>
      'यह बातचीत भर गई है। फ़ीडबैक भेजें से नया संदेश भेजें।';

  @override
  String get replyTooSoon => 'फिर से जवाब देने से पहले कुछ सेकंड रुकें।';

  @override
  String get replyRefused => 'आपका जवाब नहीं भेजा जा सका।';

  @override
  String get noMessages => 'अभी कोई संदेश नहीं';

  @override
  String get noMessagesBody =>
      'और → फ़ीडबैक भेजें से हमें कोई सुझाव या समस्या भेजें, हमारे जवाब यहाँ दिखेंगे।';

  @override
  String feedbackSubject(String kind) {
    return 'Kharcha feedback: $kind';
  }

  @override
  String get sendFileTitle => 'यह फ़ाइल हमें भेजें';

  @override
  String get sendFileBody =>
      'ताकि हम देख सकें कि यह इम्पोर्ट क्यों नहीं हुई और इसे ठीक कर सकें। फ़ैसला आपका है; भेजें दबाने तक कुछ नहीं जाता।';

  @override
  String get sendFileAction => 'भेजें';

  @override
  String get sendFileConfirmTitle => 'यह फ़ाइल Kharcha टीम को भेजें?';

  @override
  String get sendFileConfirmBody =>
      'इस फ़ाइल में आपकी एंट्री हैं: नाम, रकम और नोट। इसे सिर्फ़ Kharcha टीम खोल सकती है। हम इसे सिर्फ़ यह इम्पोर्ट ठीक करने के लिए इस्तेमाल करेंगे, और ठीक होने पर मिटा देंगे। पहले मिटवाने के लिए फ़ीडबैक भेजें से हमें लिखें।';

  @override
  String get sendFileConfirm => 'फ़ाइल भेजें';

  @override
  String get sendFileSending => 'भेजी जा रही है…';

  @override
  String get sendFileSent =>
      'भेज दी गई। धन्यवाद, हम इसे देखकर अपडेट में ठीक करेंगे।';

  @override
  String get sendFileQueued => 'आपके ऑनलाइन होने पर भेज दी जाएगी।';

  @override
  String get sendFileTooLarge =>
      'यह फ़ाइल यहाँ से भेजने के लिए बहुत बड़ी है (4 MB से ज़्यादा)। इसे ईमेल कर दें।';

  @override
  String get sendFileFailed =>
      'भेजी नहीं जा सकी। इंटरनेट देखकर फिर कोशिश करें।';

  @override
  String get importKharchaBackup =>
      'यह Kharcha का बैकअप है। बैकअप इम्पोर्ट नहीं, रीस्टोर होता है: रीस्टोर करने पर ऐप में जो है, वह बैकअप से बदल जाता है।';

  @override
  String get restoreThisBackup => 'यह बैकअप रीस्टोर करें';

  @override
  String get logo => 'लोगो';

  @override
  String get logoFromName => 'नाम से';

  @override
  String logoFromNameFound(String bank) {
    return '$bank · नाम से';
  }

  @override
  String get logoNoneFound => 'नाम में कोई बैंक नहीं: खुद चुनें';

  @override
  String get logoNone => 'कोई लोगो नहीं';

  @override
  String get logoPhoto => 'आपकी तस्वीर';

  @override
  String get logoChoosePhoto => 'फ़ोटो से चुनें';

  @override
  String get logoOtherCountries => 'दूसरे देश';

  @override
  String get logoPhotoFailed =>
      'यह तस्वीर इस्तेमाल नहीं हो सकी। कोई और आज़माएँ।';

  @override
  String get warranties => 'वारंटी';

  @override
  String get warranty => 'वारंटी';

  @override
  String get warrantyNone => 'कोई नहीं';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '1 महीना',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल',
      one: '1 साल',
    );
    return '$_temp0';
  }

  @override
  String get warrantyPickEnd => 'आख़िरी तारीख़ चुनें';

  @override
  String get warrantyItem => 'सामान';

  @override
  String get warrantyItemHint => 'फ्रिज, फ़ोन, एसी…';

  @override
  String get warrantyItemRequired => 'सामान का नाम लिखें';

  @override
  String warrantyEndsRemind(String date) {
    return '$date को ख़त्म · हम 30 और 7 दिन पहले याद दिलाएँगे';
  }

  @override
  String warrantyEnds(String date) {
    return '$date को ख़त्म';
  }

  @override
  String warrantyEndedOn(String date) {
    return '$date को ख़त्म हो गई';
  }

  @override
  String get warrantyEnded => 'ख़त्म';

  @override
  String get warrantyEndsToday => 'आज ख़त्म';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
    );
    return '$_temp0';
  }

  @override
  String get warrantyEndingSoon => 'जल्द ख़त्म होने वाली';

  @override
  String get warrantyActive => 'चालू';

  @override
  String warrantyUntil(String date) {
    return '$date तक';
  }

  @override
  String get addWarranty => 'वारंटी जोड़ें';

  @override
  String get editWarranty => 'वारंटी एडिट करें';

  @override
  String get warrantyShop => 'दुकान';

  @override
  String get warrantyShopHint => 'कहाँ से ख़रीदा (वैकल्पिक)';

  @override
  String get warrantyBoughtOn => 'ख़रीदने की तारीख़';

  @override
  String get warrantyLength => 'वारंटी की अवधि';

  @override
  String get warrantyPrice => 'क़ीमत (वैकल्पिक)';

  @override
  String get warrantyPhotos => 'फ़ोटो';

  @override
  String get warrantyPhotosHint => 'रसीद और वारंटी कार्ड';

  @override
  String get addPhoto => 'फ़ोटो जोड़ें';

  @override
  String get warrantiesEmptyTitle => 'अभी कोई वारंटी नहीं';

  @override
  String get warrantiesEmptyBody =>
      'हर वारंटी की आख़िरी तारीख़ और रसीद यहाँ रखें, ख़त्म होने से पहले हम याद दिलाएँगे। किसी खर्च में भी \"और जोड़ें\" से वारंटी जोड़ सकते हैं।';

  @override
  String get deleteWarrantyTitle => 'यह वारंटी डिलीट करें?';

  @override
  String get deleteWarrantyBody => 'इसकी फ़ोटो भी डिलीट हो जाएँगी।';

  @override
  String get deleteLinkedWarrantyBody => 'खर्च और उसकी रसीदें बनी रहेंगी।';

  @override
  String get warrantyDeleted => 'वारंटी डिलीट हो गई';

  @override
  String warrantyReminderTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'वारंटी $days दिन में ख़त्म हो रही है',
      one: 'वारंटी कल ख़त्म हो रही है',
    );
    return '$_temp0';
  }

  @override
  String warrantyReminderBody(String item, String date) {
    return '$item · $date को ख़त्म';
  }

  @override
  String warrantyEndingCount(int count) {
    return '$count जल्द ख़त्म';
  }

  @override
  String get warrantyFromExpenseHint => 'फ़ोटो खर्च की रसीदों से आती हैं।';

  @override
  String get arrangeHome => 'होम सजाएँ';

  @override
  String get arrangeHomeHint => 'किसी हिस्से को हैंडल से खींचें, या छिपाएँ';

  @override
  String get homeHide => 'छिपाएँ';

  @override
  String homeMove(String section) {
    return '$section खिसकाएँ';
  }

  @override
  String get addToHome => 'होम पर जोड़ें';

  @override
  String get homeAllShown => 'सब कुछ होम पर है।';

  @override
  String get homeReset => 'पहले जैसा';

  @override
  String get homeSectionSummary => 'नेट वर्थ कार्ड';

  @override
  String get homeSectionQuickActions => 'झटपट बटन';

  @override
  String get spendingByCategory => 'श्रेणी के हिसाब से खर्च';

  @override
  String get warrantiesEndingSoon => 'जल्द ख़त्म होने वाली वारंटी';

  @override
  String get homeAboutSummary => 'नेट वर्थ, आमदनी और खर्च, बजट';

  @override
  String get homeAboutQuickActions => 'एंट्री जल्दी जोड़ने के बटन';

  @override
  String get homeAboutAccounts => 'हर खाता और उसका बैलेंस';

  @override
  String get homeAboutAttention => 'सीमा के पास बजट, भुगतान, उधार';

  @override
  String get homeAboutRecent => 'आपकी ताज़ा एंट्री';

  @override
  String get homeAboutSpending => 'महीने का खर्च, सबसे बड़ा पहले';

  @override
  String get homeAboutPeople => 'कौन आपको देगा, आपको किसे देना है';

  @override
  String homeAboutWarranties(int days) {
    return '$days दिनों में ख़त्म होने वाली';
  }

  @override
  String get homeAboutToPay => 'जो अभी चुकाना है, सबसे पहले वाला ऊपर';

  @override
  String get homeAboutRecurring => 'अगले दोहराए जाने वाले भुगतान';

  @override
  String get homeAboutBudgets => 'इस महीने हर श्रेणी का बजट';

  @override
  String get homeSectionEmpty => 'अभी यहाँ कुछ नहीं';

  @override
  String get quickActionsChoose => 'चुनें';

  @override
  String quickActionsAtLeast(int count) {
    return 'कम से कम $count रखें';
  }

  @override
  String get homeMoveHandle => 'खिसकाएँ';

  @override
  String get arrangeIntroTitle => 'नया: होम अपने हिसाब से सजाएँ';

  @override
  String get arrangeIntroBody =>
      'होम सजाएँ पर टैप करें, या किसी हिस्से को दबाकर रखें: हिस्से आगे-पीछे करें, छिपाएँ, और खर्च, लोग और वारंटी जैसे नए हिस्से जोड़ें।';

  @override
  String get tryIt => 'आज़माएँ';

  @override
  String get duplicate => 'कॉपी बनाएँ';

  @override
  String get duplicateEllipsis => 'कॉपी बनाएँ…';

  @override
  String get duplicateHint =>
      'एक कॉपी खुलती है, ताकि पहले तारीख़ या कुछ और बदल सकें';

  @override
  String duplicateNote(String date) {
    return '$date वाली एंट्री की कॉपी';
  }

  @override
  String get addAgainToday => 'आज फिर से जोड़ें';

  @override
  String get addAgainTodayHint =>
      'आज की तारीख़ से कॉपी सेव हो जाती है, वापस भी ले सकते हैं';

  @override
  String get addedAgain => 'आज के लिए फिर से जुड़ गया';

  @override
  String get compactLists => 'कॉम्पैक्ट सूचियाँ';

  @override
  String get compactListsHint =>
      'छोटी पंक्तियाँ, ताकि स्क्रीन पर ज़्यादा एंट्री दिखें';

  @override
  String get homeCard => 'होम कार्ड';

  @override
  String get homeCardGreen => 'हरा';

  @override
  String get homeCardDeep => 'गहरा हरा';

  @override
  String addToAccount(String account) {
    return '$account में जोड़ें';
  }

  @override
  String get addHere => 'यहाँ जोड़ें';

  @override
  String get calculator => 'कैलकुलेटर';

  @override
  String calculatorUse(String amount) {
    return '$amount इस्तेमाल करें';
  }

  @override
  String get currencyCommon => 'आम';

  @override
  String get currencyAll => 'सभी मुद्राएँ';

  @override
  String get fileNotOpened =>
      'यह फ़ाइल नहीं खुल सकी। अगर यह Google Drive या किसी दूसरे ऐप में है, तो पहले इसे फ़ोन में डाउनलोड करें, फिर दोबारा चुनें।';
}

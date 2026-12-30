import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ne.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('ne'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kharcha'**
  String get appTitle;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @addTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransactionTitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your month at a glance: balance, budgets and recent spending.'**
  String get homeEmpty;

  /// No description provided for @transactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every expense, income and transfer, grouped by day.'**
  String get transactionsEmpty;

  /// No description provided for @reportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Charts for any date range, with your full history.'**
  String get reportsEmpty;

  /// No description provided for @addEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log an expense in three taps.'**
  String get addEmpty;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders, currency, privacy, theme, language'**
  String get settingsHint;

  /// No description provided for @settingsMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get settingsMoney;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @backupAndData.
  ///
  /// In en, this message translates to:
  /// **'Backup & data'**
  String get backupAndData;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @backedUpDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Backed up today} =1{Backed up yesterday} other{Backed up {days} days ago}}'**
  String backedUpDays(int days);

  /// No description provided for @budgetUsed.
  ///
  /// In en, this message translates to:
  /// **'{pct}% used'**
  String budgetUsed(int pct);

  /// Under the percentage inside the budget ring on Home ("42%" over "used").
  ///
  /// In en, this message translates to:
  /// **'used'**
  String get budgetUsedShort;

  /// No description provided for @budgetCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget} other{{count} budgets}}'**
  String budgetCount(int count);

  /// No description provided for @typeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typeExpense;

  /// No description provided for @typeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get typeIncome;

  /// No description provided for @typeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get typeTransfer;

  /// No description provided for @actionLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get actionLoan;

  /// No description provided for @actionInvest.
  ///
  /// In en, this message translates to:
  /// **'Invest'**
  String get actionInvest;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get deleted;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromAccount;

  /// No description provided for @toAccount.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toAccount;

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get paidFrom;

  /// No description provided for @receivedIn.
  ///
  /// In en, this message translates to:
  /// **'Received in'**
  String get receivedIn;

  /// No description provided for @whenLabel.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get whenLabel;

  /// No description provided for @otherDay.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherDay;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDay;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get addMore;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @notePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get notePlaceholder;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @tagsHint.
  ///
  /// In en, this message translates to:
  /// **'Comma separated, e.g. office, lunch'**
  String get tagsHint;

  /// No description provided for @receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receipts;

  /// No description provided for @addReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt'**
  String get addReceipt;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @receives.
  ///
  /// In en, this message translates to:
  /// **'Receives'**
  String get receives;

  /// No description provided for @rateLabel.
  ///
  /// In en, this message translates to:
  /// **'1 {from} = {rate} {to}'**
  String rateLabel(String from, String rate, String to);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @problemAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get problemAmount;

  /// No description provided for @problemAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get problemAccount;

  /// No description provided for @problemDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose where the money goes'**
  String get problemDestination;

  /// No description provided for @problemSameAccount.
  ///
  /// In en, this message translates to:
  /// **'Pick two different accounts'**
  String get problemSameAccount;

  /// No description provided for @problemConversion.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get problemConversion;

  /// No description provided for @receiptFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t attach that image. Try another photo.'**
  String get receiptFailed;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Note, amount, category or tag'**
  String get searchHint;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @kindAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get kindAll;

  /// No description provided for @kindExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get kindExpenses;

  /// No description provided for @kindTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get kindTransfers;

  /// No description provided for @noEntriesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing this month'**
  String get noEntriesThisMonth;

  /// No description provided for @noEntriesThisMonthBody.
  ///
  /// In en, this message translates to:
  /// **'Entries you add for this month show up here.'**
  String get noEntriesThisMonthBody;

  /// No description provided for @showPeriod.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showPeriod;

  /// No description provided for @pickMonth.
  ///
  /// In en, this message translates to:
  /// **'Pick a month…'**
  String get pickMonth;

  /// No description provided for @filterAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get filterAccount;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get filterTag;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @noTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to log your first expense.'**
  String get noTransactionsBody;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatches;

  /// No description provided for @noMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or clear the filters.'**
  String get noMatchesBody;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editTransaction;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferTitle;

  /// No description provided for @exchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get exchangeRate;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @accountsAsGrid.
  ///
  /// In en, this message translates to:
  /// **'Show as a grid'**
  String get accountsAsGrid;

  /// No description provided for @accountsAsRow.
  ///
  /// In en, this message translates to:
  /// **'Show in a row'**
  String get accountsAsRow;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get accountType;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @excludeFromTotal.
  ///
  /// In en, this message translates to:
  /// **'Exclude from net worth'**
  String get excludeFromTotal;

  /// No description provided for @excludeFromTotalHint.
  ///
  /// In en, this message translates to:
  /// **'For savings or money you don\'t spend from'**
  String get excludeFromTotalHint;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @netWorthLoans.
  ///
  /// In en, this message translates to:
  /// **'Include loans'**
  String get netWorthLoans;

  /// No description provided for @netWorthLoansHint.
  ///
  /// In en, this message translates to:
  /// **'What people owe you, minus what you owe them'**
  String get netWorthLoansHint;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @customHint.
  ///
  /// In en, this message translates to:
  /// **'Any other bank, wallet or cash'**
  String get customHint;

  /// No description provided for @duplicateAccountName.
  ///
  /// In en, this message translates to:
  /// **'You already have an account called {name}'**
  String duplicateAccountName(String name);

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get nameRequired;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get invalidAmount;

  /// No description provided for @notInTotal.
  ///
  /// In en, this message translates to:
  /// **'Not in total'**
  String get notInTotal;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountTypeBank;

  /// No description provided for @accountTypeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get accountTypeWallet;

  /// No description provided for @accountTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get accountTypeCard;

  /// No description provided for @accountTypeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountTypeSavings;

  /// No description provided for @chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get chooseAccount;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @thisCycle.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisCycle;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

  /// No description provided for @spentIn.
  ///
  /// In en, this message translates to:
  /// **'Spent · {period}'**
  String spentIn(String period);

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @overdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String overdueCount(int count);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @hideBalances.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get hideBalances;

  /// No description provided for @showBalances.
  ///
  /// In en, this message translates to:
  /// **'Show balances'**
  String get showBalances;

  /// No description provided for @yourMoney.
  ///
  /// In en, this message translates to:
  /// **'Your money'**
  String get yourMoney;

  /// No description provided for @accountArchived.
  ///
  /// In en, this message translates to:
  /// **'Account archived'**
  String get accountArchived;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get saveExpense;

  /// No description provided for @saveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save income'**
  String get saveIncome;

  /// No description provided for @saveTransfer.
  ///
  /// In en, this message translates to:
  /// **'Save transfer'**
  String get saveTransfer;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @tagCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}}'**
  String tagCount(int count);

  /// No description provided for @receiptCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 receipt} other{{count} receipts}}'**
  String receiptCount(int count);

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @overallBudget.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get overallBudget;

  /// No description provided for @overallBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'Everything you spend this month'**
  String get overallBudgetHint;

  /// No description provided for @addBudget.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get addBudget;

  /// No description provided for @setBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a budget'**
  String get setBudget;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get editBudget;

  /// No description provided for @removeBudget.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get removeBudget;

  /// No description provided for @copyLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Copy last month'**
  String get copyLastMonth;

  /// No description provided for @copiedBudgets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to copy from last month} =1{Copied 1 budget} other{Copied {count} budgets}}'**
  String copiedBudgets(int count);

  /// No description provided for @noBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get noBudgets;

  /// No description provided for @noBudgetsBody.
  ///
  /// In en, this message translates to:
  /// **'Set a limit for the month or for a category, and watch it fill as you spend.'**
  String get noBudgetsBody;

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budgetOver(String amount);

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetLimit;

  /// No description provided for @previousCycle.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousCycle;

  /// No description provided for @nextCycle.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextCycle;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @youllReceive.
  ///
  /// In en, this message translates to:
  /// **'You\'ll receive'**
  String get youllReceive;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get addPerson;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personName;

  /// No description provided for @person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get person;

  /// No description provided for @choosePerson.
  ///
  /// In en, this message translates to:
  /// **'Choose a person'**
  String get choosePerson;

  /// No description provided for @noPeople.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get noPeople;

  /// No description provided for @noPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Add someone you lend to or borrow from.'**
  String get noPeopleBody;

  /// No description provided for @owesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get owesYou;

  /// No description provided for @youOweThem.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOweThem;

  /// No description provided for @startingBalance.
  ///
  /// In en, this message translates to:
  /// **'Starting balance'**
  String get startingBalance;

  /// No description provided for @startingBalanceOptional.
  ///
  /// In en, this message translates to:
  /// **'Starting balance (optional)'**
  String get startingBalanceOptional;

  /// No description provided for @startingBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Money you already owed each other before. It doesn\'t touch any account.'**
  String get startingBalanceHint;

  /// No description provided for @theyOweMe.
  ///
  /// In en, this message translates to:
  /// **'They owe me'**
  String get theyOweMe;

  /// No description provided for @iOweThem.
  ///
  /// In en, this message translates to:
  /// **'I owe them'**
  String get iOweThem;

  /// No description provided for @owedYouBefore.
  ///
  /// In en, this message translates to:
  /// **'Owed you'**
  String get owedYouBefore;

  /// No description provided for @youOwedBefore.
  ///
  /// In en, this message translates to:
  /// **'You owed'**
  String get youOwedBefore;

  /// No description provided for @startingBalanceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Starting balance deleted'**
  String get startingBalanceDeleted;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @iGave.
  ///
  /// In en, this message translates to:
  /// **'I gave'**
  String get iGave;

  /// No description provided for @iReceived.
  ///
  /// In en, this message translates to:
  /// **'I received'**
  String get iReceived;

  /// No description provided for @settleUp.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get settleUp;

  /// No description provided for @typeUdhaar.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get typeUdhaar;

  /// No description provided for @saveUdhaar.
  ///
  /// In en, this message translates to:
  /// **'Save loan'**
  String get saveUdhaar;

  /// No description provided for @duplicatePersonName.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your people'**
  String duplicatePersonName(String name);

  /// No description provided for @removePerson.
  ///
  /// In en, this message translates to:
  /// **'Remove person'**
  String get removePerson;

  /// No description provided for @personRemoved.
  ///
  /// In en, this message translates to:
  /// **'Person removed'**
  String get personRemoved;

  /// No description provided for @noLedger.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noLedger;

  /// No description provided for @noLedgerBody.
  ///
  /// In en, this message translates to:
  /// **'Record money you gave or received.'**
  String get noLedgerBody;

  /// No description provided for @problemPerson.
  ///
  /// In en, this message translates to:
  /// **'Choose a person'**
  String get problemPerson;

  /// No description provided for @problemCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get problemCategory;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @remindMeHint.
  ///
  /// In en, this message translates to:
  /// **'A notification on the due date'**
  String get remindMeHint;

  /// No description provided for @recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurring;

  /// No description provided for @noRecurring.
  ///
  /// In en, this message translates to:
  /// **'Nothing repeating yet'**
  String get noRecurring;

  /// No description provided for @noRecurringBody.
  ///
  /// In en, this message translates to:
  /// **'When adding an entry, tap Repeat to make it recur.'**
  String get noRecurringBody;

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextOn(String date);

  /// No description provided for @stopRepeating.
  ///
  /// In en, this message translates to:
  /// **'Stop repeating'**
  String get stopRepeating;

  /// No description provided for @stoppedRepeating.
  ///
  /// In en, this message translates to:
  /// **'Stopped repeating'**
  String get stoppedRepeating;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get reminderTitle;

  /// No description provided for @toPayReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Due today · To pay'**
  String get toPayReminderTitle;

  /// No description provided for @toPayRemindTooLate.
  ///
  /// In en, this message translates to:
  /// **'This morning\'s reminder time has passed'**
  String get toPayRemindTooLate;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'{what} · {amount}'**
  String reminderBody(String what, String amount);

  /// No description provided for @remindersSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersSection;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me to add spending'**
  String get dailyReminder;

  /// No description provided for @dailyReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Only on days you haven\'t added anything'**
  String get dailyReminderHint;

  /// No description provided for @dailyReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get dailyReminderTime;

  /// No description provided for @dailyReminderTimeLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned from when you usually add'**
  String get dailyReminderTimeLearned;

  /// No description provided for @dailyReminderTimeFixed.
  ///
  /// In en, this message translates to:
  /// **'The same time every day'**
  String get dailyReminderTimeFixed;

  /// No description provided for @dailyReminderTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get dailyReminderTimeTitle;

  /// No description provided for @dailyReminderAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get dailyReminderAutomatic;

  /// No description provided for @dailyReminderAutomaticLearned.
  ///
  /// In en, this message translates to:
  /// **'Around {time}, from when you usually add'**
  String dailyReminderAutomaticLearned(String time);

  /// No description provided for @dailyReminderAutomaticDefault.
  ///
  /// In en, this message translates to:
  /// **'{time} until it learns when you usually add'**
  String dailyReminderAutomaticDefault(String time);

  /// No description provided for @dailyReminderPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a time…'**
  String get dailyReminderPick;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Kharcha'**
  String get notificationsOff;

  /// No description provided for @notificationsOffHint.
  ///
  /// In en, this message translates to:
  /// **'Your phone blocks them, so reminders can\'t show'**
  String get notificationsOffHint;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @nudgeFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with today'**
  String get nudgeFirstTitle;

  /// No description provided for @nudgeFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first expense. It takes a few seconds.'**
  String get nudgeFirstBody;

  /// No description provided for @nudgeDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Anything spent today?'**
  String get nudgeDailyTitle;

  /// No description provided for @nudgeDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Add it now, before you forget.'**
  String get nudgeDailyBody;

  /// No description provided for @nudgeDailyTitle2.
  ///
  /// In en, this message translates to:
  /// **'Today\'s spending'**
  String get nudgeDailyTitle2;

  /// No description provided for @nudgeDailyBody2.
  ///
  /// In en, this message translates to:
  /// **'A quick entry keeps your budget right.'**
  String get nudgeDailyBody2;

  /// No description provided for @nudgeLapsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing added since {day}'**
  String nudgeLapsedTitle(String day);

  /// No description provided for @nudgeLapsedBody.
  ///
  /// In en, this message translates to:
  /// **'Catch up in a minute: what did you spend?'**
  String get nudgeLapsedBody;

  /// No description provided for @nudgeLapsedTitle2.
  ///
  /// In en, this message translates to:
  /// **'Your budget misses you'**
  String get nudgeLapsedTitle2;

  /// No description provided for @nudgeLapsedBody2.
  ///
  /// In en, this message translates to:
  /// **'Add the week\'s spending to see where you stand.'**
  String get nudgeLapsedBody2;

  /// No description provided for @nudgeLapsedTitle3.
  ///
  /// In en, this message translates to:
  /// **'Still tracking?'**
  String get nudgeLapsedTitle3;

  /// No description provided for @nudgeLapsedBody3.
  ///
  /// In en, this message translates to:
  /// **'Add what you spent, or turn these reminders off in Settings.'**
  String get nudgeLapsedBody3;

  /// No description provided for @recurringEntry.
  ///
  /// In en, this message translates to:
  /// **'Repeating payment'**
  String get recurringEntry;

  /// No description provided for @monthStart.
  ///
  /// In en, this message translates to:
  /// **'Month starts on'**
  String get monthStart;

  /// No description provided for @monthStartDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String monthStartDay(int day);

  /// No description provided for @monthStartHint.
  ///
  /// In en, this message translates to:
  /// **'When your month begins: a date, or the last working day'**
  String get monthStartHint;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get periodCustom;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get customRange;

  /// No description provided for @kindSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get kindSpending;

  /// No description provided for @whereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get whereItWent;

  /// No description provided for @whereItCameFrom.
  ///
  /// In en, this message translates to:
  /// **'Where it came from'**
  String get whereItCameFrom;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String moreCategories(int count);

  /// No description provided for @dayByDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get dayByDay;

  /// No description provided for @monthByMonth.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get monthByMonth;

  /// No description provided for @yearByYear.
  ///
  /// In en, this message translates to:
  /// **'Year by year'**
  String get yearByYear;

  /// No description provided for @avgPerDay.
  ///
  /// In en, this message translates to:
  /// **'avg {amount} a day'**
  String avgPerDay(String amount);

  /// No description provided for @avgPerMonth.
  ///
  /// In en, this message translates to:
  /// **'avg {amount} a month'**
  String avgPerMonth(String amount);

  /// No description provided for @avgPerYear.
  ///
  /// In en, this message translates to:
  /// **'avg {amount} a year'**
  String avgPerYear(String amount);

  /// No description provided for @changeVs.
  ///
  /// In en, this message translates to:
  /// **'{pct}% vs {period}'**
  String changeVs(int pct, String period);

  /// No description provided for @sameAs.
  ///
  /// In en, this message translates to:
  /// **'Same as {period}'**
  String sameAs(String period);

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get periodAll;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// No description provided for @previousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPeriod;

  /// No description provided for @balanceTrend.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceTrend;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity in this period'**
  String get noActivity;

  /// No description provided for @noActivityBody.
  ///
  /// In en, this message translates to:
  /// **'Try another period or clear the filters.'**
  String get noActivityBody;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportScope.
  ///
  /// In en, this message translates to:
  /// **'What to export'**
  String get exportScope;

  /// No description provided for @exportView.
  ///
  /// In en, this message translates to:
  /// **'This view'**
  String get exportView;

  /// No description provided for @exportAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get exportAll;

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormat;

  /// No description provided for @formatExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get formatExcel;

  /// No description provided for @formatCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get formatCsv;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get saveToDevice;

  /// No description provided for @savedFile.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String savedFile(String name);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the file. Try again.'**
  String get exportFailed;

  /// No description provided for @exportHint.
  ///
  /// In en, this message translates to:
  /// **'Same columns as Hysab Kytab, so you can import it back anytime.'**
  String get exportHint;

  /// No description provided for @exportAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your full history as Excel or CSV'**
  String get exportAllSubtitle;

  /// No description provided for @eraseAll.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get eraseAll;

  /// No description provided for @eraseAllHint.
  ///
  /// In en, this message translates to:
  /// **'Start fresh, for example before importing again'**
  String get eraseAllHint;

  /// No description provided for @eraseAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase all data?'**
  String get eraseAllTitle;

  /// No description provided for @eraseAllMessage.
  ///
  /// In en, this message translates to:
  /// **'Every entry, account, person, budget and receipt on this phone is deleted and Kharcha starts fresh. Your settings stay. Back up first if you might want it back.'**
  String get eraseAllMessage;

  /// No description provided for @eraseAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Erase everything'**
  String get eraseAllConfirm;

  /// No description provided for @eraseAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything was erased'**
  String get eraseAllDone;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of total'**
  String ofTotal(int percent);

  /// No description provided for @exportEverything.
  ///
  /// In en, this message translates to:
  /// **'Export everything'**
  String get exportEverything;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get lastBackup;

  /// No description provided for @lastBackupAt.
  ///
  /// In en, this message translates to:
  /// **'{date} · {place}'**
  String lastBackupAt(String date, String place);

  /// No description provided for @noBackupYet.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get noBackupYet;

  /// No description provided for @noBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Back up now so a lost or reset phone never costs you your records.'**
  String get noBackupBody;

  /// No description provided for @placeFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get placeFile;

  /// No description provided for @placeDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get placeDrive;

  /// No description provided for @placeDevice.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get placeDevice;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupToFile.
  ///
  /// In en, this message translates to:
  /// **'Save backup to a file'**
  String get backupToFile;

  /// No description provided for @backupToFileHint.
  ///
  /// In en, this message translates to:
  /// **'Keep it anywhere: Downloads, a USB drive, email'**
  String get backupToFileHint;

  /// No description provided for @backupToDrive.
  ///
  /// In en, this message translates to:
  /// **'Back up to Google Drive'**
  String get backupToDrive;

  /// No description provided for @backupToDriveHint.
  ///
  /// In en, this message translates to:
  /// **'Into a “Kharcha Backups” folder in your own Drive'**
  String get backupToDriveHint;

  /// No description provided for @encryptBackup.
  ///
  /// In en, this message translates to:
  /// **'Protect with a passphrase'**
  String get encryptBackup;

  /// No description provided for @encryptHint.
  ///
  /// In en, this message translates to:
  /// **'AES-256. A forgotten passphrase can\'t be recovered.'**
  String get encryptHint;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @passphraseHint.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passphraseHint;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupUploaded.
  ///
  /// In en, this message translates to:
  /// **'Backed up to Google Drive'**
  String get backupUploaded;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup didn\'t finish. Your data is unchanged; try again.'**
  String get backupFailed;

  /// No description provided for @autoBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get autoBackupSection;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Weekly backup'**
  String get autoBackup;

  /// No description provided for @autoBackupHint.
  ///
  /// In en, this message translates to:
  /// **'To Google Drive when connected, plus a copy on this phone'**
  String get autoBackupHint;

  /// No description provided for @wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get wifiOnly;

  /// No description provided for @wifiOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use mobile data for Drive backups'**
  String get wifiOnlyHint;

  /// No description provided for @driveConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Drive'**
  String get driveConnect;

  /// No description provided for @driveConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Kharcha can only see the backups it creates'**
  String get driveConnectHint;

  /// No description provided for @driveDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get driveDisconnect;

  /// No description provided for @driveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Drive isn\'t set up in this build. File backups work everywhere.'**
  String get driveUnavailable;

  /// No description provided for @driveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Google Drive. Check your connection and try again.'**
  String get driveFailed;

  /// No description provided for @restoreSection.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreSection;

  /// No description provided for @restoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get restoreFromFile;

  /// No description provided for @restoreFromDrive.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive'**
  String get restoreFromDrive;

  /// No description provided for @restoreFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Copies on this phone'**
  String get restoreFromDevice;

  /// No description provided for @restoreFromDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Made automatically each week and before imports and restores'**
  String get restoreFromDeviceHint;

  /// No description provided for @noBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No backups found'**
  String get noBackupsFound;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreTitle;

  /// No description provided for @restoreMade.
  ///
  /// In en, this message translates to:
  /// **'Made'**
  String get restoreMade;

  /// No description provided for @restoreEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get restoreEntries;

  /// No description provided for @restoreDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get restoreDates;

  /// No description provided for @restoreApp.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get restoreApp;

  /// No description provided for @encryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Passphrase protected'**
  String get encryptedBackup;

  /// No description provided for @restoreMode.
  ///
  /// In en, this message translates to:
  /// **'How to restore'**
  String get restoreMode;

  /// No description provided for @modeReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get modeReplace;

  /// No description provided for @modeReplaceHint.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s data is replaced by the backup.'**
  String get modeReplaceHint;

  /// No description provided for @modeMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get modeMerge;

  /// No description provided for @modeMergeHint.
  ///
  /// In en, this message translates to:
  /// **'Keep this phone\'s data and add what\'s missing from the backup. Where both have the same entry, the newer edit wins.'**
  String get modeMergeHint;

  /// No description provided for @restoreReplaceButton.
  ///
  /// In en, this message translates to:
  /// **'Replace my data'**
  String get restoreReplaceButton;

  /// No description provided for @restoreMergeButton.
  ///
  /// In en, this message translates to:
  /// **'Merge into my data'**
  String get restoreMergeButton;

  /// No description provided for @safetyCopyNote.
  ///
  /// In en, this message translates to:
  /// **'A copy of your current data is kept on this phone first.'**
  String get safetyCopyNote;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoring;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get restoreDone;

  /// No description provided for @restoreVerified.
  ///
  /// In en, this message translates to:
  /// **'Every file matched its checksum and the database passed its integrity check.'**
  String get restoreVerified;

  /// No description provided for @restoreSummary.
  ///
  /// In en, this message translates to:
  /// **'{accounts} accounts · {entries} entries · {receipts} receipts'**
  String restoreSummary(int accounts, int entries, int receipts);

  /// No description provided for @failNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Kharcha backup file.'**
  String get failNotBackup;

  /// No description provided for @failNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer Kharcha. Update the app, then try again.'**
  String get failNewer;

  /// No description provided for @failPassphrase.
  ///
  /// In en, this message translates to:
  /// **'That passphrase doesn\'t open this backup.'**
  String get failPassphrase;

  /// No description provided for @failDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged: a checksum doesn\'t match. Your data is unchanged.'**
  String get failDamaged;

  /// No description provided for @failIntegrity.
  ///
  /// In en, this message translates to:
  /// **'The database in this backup is damaged. Your data is unchanged.'**
  String get failIntegrity;

  /// No description provided for @failConflict.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t merge this backup. Your data is unchanged; try Replace instead.'**
  String get failConflict;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importTitle;

  /// No description provided for @importTile.
  ///
  /// In en, this message translates to:
  /// **'Import from Hysab Kytab'**
  String get importTile;

  /// No description provided for @importTileHint.
  ///
  /// In en, this message translates to:
  /// **'Also Kharcha exports and other CSV files'**
  String get importTileHint;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'In Hysab Kytab, open More → Export → Export All, then choose that file here. Kharcha exports and CSV files from other apps work too.'**
  String get importIntro;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get reading;

  /// No description provided for @importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this file. Choose an Excel (.xls, .xlsx) or CSV file.'**
  String get importUnreadable;

  /// No description provided for @importEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries found in this file.'**
  String get importEmpty;

  /// No description provided for @importBackupFile.
  ///
  /// In en, this message translates to:
  /// **'This is an app backup (.db), which can\'t be imported. In Hysab Kytab, open More → Export → Export All to save an Excel file, then choose that file here.'**
  String get importBackupFile;

  /// No description provided for @importEncrypted.
  ///
  /// In en, this message translates to:
  /// **'This file is password-protected. Open it in Excel or Google Sheets, save a copy without the password, then choose that copy here.'**
  String get importEncrypted;

  /// No description provided for @mapColumns.
  ///
  /// In en, this message translates to:
  /// **'Match the columns'**
  String get mapColumns;

  /// No description provided for @mapColumnsHint.
  ///
  /// In en, this message translates to:
  /// **'Tell Kharcha which column holds what. Negative amounts are expenses unless there\'s a type column.'**
  String get mapColumnsHint;

  /// No description provided for @colAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get colAmount;

  /// No description provided for @colType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @notInFile.
  ///
  /// In en, this message translates to:
  /// **'Not in file'**
  String get notInFile;

  /// No description provided for @dateOrder.
  ///
  /// In en, this message translates to:
  /// **'Date order'**
  String get dateOrder;

  /// No description provided for @defaultAccount.
  ///
  /// In en, this message translates to:
  /// **'Account for rows without one'**
  String get defaultAccount;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @importReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get importReady;

  /// No description provided for @importNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new entries} =1{1 new entry} other{{count} new entries}}'**
  String importNew(int count);

  /// No description provided for @importAlready.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 already imported} other{{count} already imported}}'**
  String importAlready(int count);

  /// No description provided for @importWarnings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row needs a look} other{{count} rows need a look}}'**
  String importWarnings(int count);

  /// No description provided for @warnUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: couldn\'t read the date or amount, so it\'s skipped'**
  String warnUnreadable(int row);

  /// No description provided for @warnUnpaired.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: a transfer with no matching row, kept as an adjustment on {account}'**
  String warnUnpaired(int row, String account);

  /// No description provided for @warnZeroAmount.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: an amount of 0, so it\'s skipped'**
  String warnZeroAmount(int row);

  /// No description provided for @warnNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: no account name, so it\'s put in {account}'**
  String warnNoAccount(int row, String account);

  /// No description provided for @warnNoDate.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: no date in the file, so it\'s on the day of the row above, tagged {tag}'**
  String warnNoDate(int row, String tag);

  /// Tag on imported rows that had no date in the Hysab Kytab file
  ///
  /// In en, this message translates to:
  /// **'Date missing'**
  String get tagDateMissing;

  /// No description provided for @namesTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts and people'**
  String get namesTitle;

  /// No description provided for @namesHint.
  ///
  /// In en, this message translates to:
  /// **'Hysab Kytab keeps people as accounts. Mark who\'s a person and their transfers become loans.'**
  String get namesHint;

  /// No description provided for @roleAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get roleAccount;

  /// No description provided for @rolePerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get rolePerson;

  /// No description provided for @nameExisting.
  ///
  /// In en, this message translates to:
  /// **'Already in Kharcha'**
  String get nameExisting;

  /// No description provided for @nameEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Opening balance only} =1{1 entry} other{{count} entries}}'**
  String nameEntries(int count);

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importButton;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importing;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importDone;

  /// No description provided for @reportImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get reportImported;

  /// No description provided for @reportDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Already there'**
  String get reportDuplicates;

  /// No description provided for @reportSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not imported'**
  String get reportSkipped;

  /// No description provided for @reportAccounts.
  ///
  /// In en, this message translates to:
  /// **'New accounts'**
  String get reportAccounts;

  /// No description provided for @reportPeople.
  ///
  /// In en, this message translates to:
  /// **'New people'**
  String get reportPeople;

  /// No description provided for @reportCategories.
  ///
  /// In en, this message translates to:
  /// **'New categories'**
  String get reportCategories;

  /// No description provided for @skipBetweenPeople.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: a transfer between two people isn\'t imported'**
  String skipBetweenPeople(int row);

  /// No description provided for @skipPersonAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: an unpaired transfer on a person isn\'t imported'**
  String skipPersonAdjustment(int row);

  /// No description provided for @skipSameAccount.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: a transfer from an account to itself isn\'t imported'**
  String skipSameAccount(int row);

  /// No description provided for @importNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Everything in this file is already in Kharcha.'**
  String get importNothingNew;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'The import didn\'t finish. Nothing was changed; try again.'**
  String get importFailed;

  /// No description provided for @backupNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your data'**
  String get backupNudgeTitle;

  /// No description provided for @backupNudgeNever.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t made a backup yet.'**
  String get backupNudgeNever;

  /// No description provided for @backupNudgeDays.
  ///
  /// In en, this message translates to:
  /// **'Last backup {days} days ago.'**
  String backupNudgeDays(int days);

  /// No description provided for @integrityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data needs attention'**
  String get integrityTitle;

  /// No description provided for @integrityBody.
  ///
  /// In en, this message translates to:
  /// **'A safety check found damage. Restore from a backup to be safe.'**
  String get integrityBody;

  /// No description provided for @monthStartLastWorking.
  ///
  /// In en, this message translates to:
  /// **'Last working day'**
  String get monthStartLastWorking;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @hapticsHint.
  ///
  /// In en, this message translates to:
  /// **'Gentle taps when you choose, save or delete'**
  String get hapticsHint;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockHint.
  ///
  /// In en, this message translates to:
  /// **'A PIN, or your fingerprint or face, to open Kharcha'**
  String get appLockHint;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @turnOnLock.
  ///
  /// In en, this message translates to:
  /// **'Turn on app lock'**
  String get turnOnLock;

  /// No description provided for @choosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN'**
  String get choosePin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get confirmPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'Those didn\'t match. Try again.'**
  String get pinMismatch;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @currentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get currentPin;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get wrongPin;

  /// No description provided for @pinPaused.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {time}.'**
  String pinPaused(String time);

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @forgotPinReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn off Kharcha\'s lock'**
  String get forgotPinReason;

  /// No description provided for @lockTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'App lock is off. You can set a new PIN in More → App lock.'**
  String get lockTurnedOff;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Kharcha'**
  String get unlockReason;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face'**
  String get useBiometrics;

  /// No description provided for @useBiometricsHint.
  ///
  /// In en, this message translates to:
  /// **'Unlock without typing your PIN'**
  String get useBiometricsHint;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @turnOffLock.
  ///
  /// In en, this message translates to:
  /// **'Turn off app lock'**
  String get turnOffLock;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfter;

  /// No description provided for @lockAfterHint.
  ///
  /// In en, this message translates to:
  /// **'How long Kharcha can be in the background'**
  String get lockAfterHint;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockImmediately;

  /// No description provided for @lockSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} seconds'**
  String lockSeconds(int n);

  /// No description provided for @lockMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute} other{{n} minutes}}'**
  String lockMinutes(int n);

  /// No description provided for @lockIsOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get lockIsOn;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Know where your money goes'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add an expense in seconds. Kharcha keeps the totals, budgets and reports.'**
  String get welcomeBody;

  /// No description provided for @promiseOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline. No sign-up, ever.'**
  String get promiseOffline;

  /// No description provided for @promiseBackup.
  ///
  /// In en, this message translates to:
  /// **'Backups to your phone or your own Google Drive'**
  String get promiseBackup;

  /// No description provided for @promisePayday.
  ///
  /// In en, this message translates to:
  /// **'Budgets that follow your payday'**
  String get promisePayday;

  /// No description provided for @promiseFree.
  ///
  /// In en, this message translates to:
  /// **'Free, with no ads, ever'**
  String get promiseFree;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'You can change these anytime in More.'**
  String get setupBody;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @countryHint.
  ///
  /// In en, this message translates to:
  /// **'Shows your country\'s banks and wallets when you add an account'**
  String get countryHint;

  /// No description provided for @countryOther.
  ///
  /// In en, this message translates to:
  /// **'Other / international'**
  String get countryOther;

  /// No description provided for @banksIn.
  ///
  /// In en, this message translates to:
  /// **'Banks and wallets in'**
  String get banksIn;

  /// No description provided for @mostUsedFirst.
  ///
  /// In en, this message translates to:
  /// **'Most used first'**
  String get mostUsedFirst;

  /// No description provided for @mostUsedFirstOn.
  ///
  /// In en, this message translates to:
  /// **'Accounts you use most come first, on Home too'**
  String get mostUsedFirstOn;

  /// No description provided for @categoriesMostUsedOn.
  ///
  /// In en, this message translates to:
  /// **'Categories you use most come first when you add an entry'**
  String get categoriesMostUsedOn;

  /// No description provided for @mostUsedFirstOff.
  ///
  /// In en, this message translates to:
  /// **'Your own order: drag the handles to arrange'**
  String get mostUsedFirstOff;

  /// No description provided for @yourOrder.
  ///
  /// In en, this message translates to:
  /// **'Your order'**
  String get yourOrder;

  /// No description provided for @toPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get toPay;

  /// No description provided for @toPayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get toPayEmptyTitle;

  /// No description provided for @toPayEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you still have to pay, like charity, a bill or money you promised, so it doesn\'t slip your mind.'**
  String get toPayEmptyBody;

  /// No description provided for @toPayAllDone.
  ///
  /// In en, this message translates to:
  /// **'All paid. Nothing left on the list.'**
  String get toPayAllDone;

  /// No description provided for @addToPay.
  ///
  /// In en, this message translates to:
  /// **'Add something to pay'**
  String get addToPay;

  /// No description provided for @editToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get editToPay;

  /// No description provided for @toPayWhat.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get toPayWhat;

  /// No description provided for @toPayWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Charity, school fee, gift for Ali…'**
  String get toPayWhatHint;

  /// No description provided for @toPayWhatRequired.
  ///
  /// In en, this message translates to:
  /// **'Say what it\'s for'**
  String get toPayWhatRequired;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @overdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {date}'**
  String overdueSince(String date);

  /// No description provided for @categoryLater.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get categoryLater;

  /// No description provided for @stillToPay.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get stillToPay;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOn(String date);

  /// No description provided for @markPaidNoEntry.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid, without adding an entry'**
  String get markPaidNoEntry;

  /// No description provided for @toPayMarkedPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked as paid'**
  String get toPayMarkedPaid;

  /// No description provided for @markNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Back on the list'**
  String get markNotPaid;

  /// No description provided for @markNotPaidHint.
  ///
  /// In en, this message translates to:
  /// **'Its entry stays; delete that separately if needed'**
  String get markNotPaidHint;

  /// No description provided for @deleteToPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this?'**
  String get deleteToPayTitle;

  /// No description provided for @deleteToPayBody.
  ///
  /// In en, this message translates to:
  /// **'It comes off your To-pay list. Any entry already recorded for it stays.'**
  String get deleteToPayBody;

  /// No description provided for @homeCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get homeCurrency;

  /// No description provided for @homeCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'For totals and new accounts'**
  String get homeCurrencyHint;

  /// No description provided for @extrasTitle.
  ///
  /// In en, this message translates to:
  /// **'A couple of extras'**
  String get extrasTitle;

  /// No description provided for @extrasBody.
  ///
  /// In en, this message translates to:
  /// **'Both are optional.'**
  String get extrasBody;

  /// No description provided for @extrasImport.
  ///
  /// In en, this message translates to:
  /// **'Coming from Hysab Kytab?'**
  String get extrasImport;

  /// No description provided for @extrasImportHint.
  ///
  /// In en, this message translates to:
  /// **'Bring your history in one go'**
  String get extrasImportHint;

  /// No description provided for @extrasLock.
  ///
  /// In en, this message translates to:
  /// **'Lock Kharcha with a PIN'**
  String get extrasLock;

  /// No description provided for @extrasLockHint.
  ///
  /// In en, this message translates to:
  /// **'Or your fingerprint or face'**
  String get extrasLockHint;

  /// No description provided for @howToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use Kharcha'**
  String get howToUse;

  /// No description provided for @tourProgress.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String tourProgress(int step, int total);

  /// No description provided for @tourAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an entry'**
  String get tourAddTitle;

  /// No description provided for @tourAddBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record money you spend or earn, a transfer between your accounts, or a loan you give or get back.'**
  String get tourAddBody;

  /// No description provided for @tourSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month at a glance'**
  String get tourSummaryTitle;

  /// No description provided for @tourSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'What you have, and this month\'s money in and out. Tap a figure to see what\'s behind it.'**
  String get tourSummaryBody;

  /// No description provided for @tourEyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide or show amounts'**
  String get tourEyeTitle;

  /// No description provided for @tourEyeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the eye to hide balances from people around you. To always open with them hidden, turn on Hide balances in More.'**
  String get tourEyeBody;

  /// No description provided for @tourAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your accounts'**
  String get tourAccountsTitle;

  /// No description provided for @tourAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'Cash, banks and wallets with their balances. Tap Accounts to add one or change it.'**
  String get tourAccountsBody;

  /// No description provided for @tourTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'One month at a time, newest first. The arrows go to other months; the chips narrow it down, or search. Swipe an entry right to edit it, left to delete it.'**
  String get tourTransactionsBody;

  /// No description provided for @tourReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Charts of where your money goes, for any month, year or dates you choose.'**
  String get tourReportsBody;

  /// No description provided for @tourMoreBody.
  ///
  /// In en, this message translates to:
  /// **'Budgets, People (loans), backups and settings. You can replay this tour from here anytime.'**
  String get tourMoreBody;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @startUsing.
  ///
  /// In en, this message translates to:
  /// **'Start using Kharcha'**
  String get startUsing;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryName;

  /// No description provided for @categoryIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoryIcon;

  /// No description provided for @categoryArchived.
  ///
  /// In en, this message translates to:
  /// **'Category archived'**
  String get categoryArchived;

  /// No description provided for @duplicateCategoryName.
  ///
  /// In en, this message translates to:
  /// **'You already have a category called {name}'**
  String duplicateCategoryName(String name);

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories here yet'**
  String get noCategories;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @noAds.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever. Your data stays on your phone unless you back it up.'**
  String get noAds;

  /// No description provided for @logosNotice.
  ///
  /// In en, this message translates to:
  /// **'Bank and wallet logos belong to their owners and are used only to help you find your accounts. Kharcha isn\'t affiliated with any of them. If you represent one and would like its logo removed, contact us and we\'ll take it down.'**
  String get logosNotice;

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// No description provided for @contactUsHint.
  ///
  /// In en, this message translates to:
  /// **'Email us, with a short technical report attached'**
  String get contactUsHint;

  /// No description provided for @copyDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get copyDiagnostics;

  /// No description provided for @diagnosticsCopied.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied. Paste them into your message.'**
  String get diagnosticsCopied;

  /// No description provided for @supportSubject.
  ///
  /// In en, this message translates to:
  /// **'Kharcha support'**
  String get supportSubject;

  /// No description provided for @hideBalancesHint.
  ///
  /// In en, this message translates to:
  /// **'Always open with totals and balances hidden'**
  String get hideBalancesHint;

  /// No description provided for @copyDiagnosticsHint.
  ///
  /// In en, this message translates to:
  /// **'A short technical report to paste into a message to us'**
  String get copyDiagnosticsHint;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet. Add one to start recording.'**
  String get noAccounts;

  /// No description provided for @bioFaceId.
  ///
  /// In en, this message translates to:
  /// **'Face ID'**
  String get bioFaceId;

  /// No description provided for @bioTouchId.
  ///
  /// In en, this message translates to:
  /// **'Touch ID'**
  String get bioTouchId;

  /// No description provided for @bioFace.
  ///
  /// In en, this message translates to:
  /// **'Face unlock'**
  String get bioFace;

  /// No description provided for @bioFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint'**
  String get bioFingerprint;

  /// No description provided for @offerBiometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Use {name} to unlock?'**
  String offerBiometricTitle(String name);

  /// No description provided for @offerBiometricBody.
  ///
  /// In en, this message translates to:
  /// **'Quicker than typing your PIN. Your PIN still works.'**
  String get offerBiometricBody;

  /// No description provided for @useBiometricNamed.
  ///
  /// In en, this message translates to:
  /// **'Use {name}'**
  String useBiometricNamed(String name);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @enableBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on {name} for Kharcha'**
  String enableBiometricReason(String name);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'What Kharcha stores, and where'**
  String get privacyPolicyHint;

  /// No description provided for @showBalancesReason.
  ///
  /// In en, this message translates to:
  /// **'Show your balances'**
  String get showBalancesReason;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'It comes off your balances and reports. You can undo right after.'**
  String get deleteEntryBody;

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get searchPeople;

  /// No description provided for @sortLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get sortLargest;

  /// No description provided for @sortSmallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest first'**
  String get sortSmallest;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortName;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortBy;

  /// No description provided for @nobodyOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes you anything right now.'**
  String get nobodyOwesYou;

  /// No description provided for @youOweNobody.
  ///
  /// In en, this message translates to:
  /// **'You don\'t owe anyone right now.'**
  String get youOweNobody;

  /// No description provided for @noneSettled.
  ///
  /// In en, this message translates to:
  /// **'No settled people yet.'**
  String get noneSettled;

  /// No description provided for @noPeopleMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches “{query}”'**
  String noPeopleMatch(String query);

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String peopleCount(int count);

  /// No description provided for @split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split;

  /// No description provided for @splitWith.
  ///
  /// In en, this message translates to:
  /// **'Split with'**
  String get splitWith;

  /// No description provided for @splitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split {amount}'**
  String splitTitle(String amount);

  /// No description provided for @splitHint.
  ///
  /// In en, this message translates to:
  /// **'Your share is saved as an expense. Each person\'s share is saved as a loan you gave.'**
  String get splitHint;

  /// No description provided for @splitYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get splitYou;

  /// No description provided for @splitEqually.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get splitEqually;

  /// No description provided for @splitLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to split'**
  String splitLeft(String amount);

  /// No description provided for @splitOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the bill'**
  String splitOver(String amount);

  /// No description provided for @splitAddsUp.
  ///
  /// In en, this message translates to:
  /// **'Adds up to {amount}'**
  String splitAddsUp(String amount);

  /// No description provided for @saveSplit.
  ///
  /// In en, this message translates to:
  /// **'Save split'**
  String get saveSplit;

  /// No description provided for @settleAmount.
  ///
  /// In en, this message translates to:
  /// **'Settle {amount}'**
  String settleAmount(String amount);

  /// No description provided for @theyPaidBack.
  ///
  /// In en, this message translates to:
  /// **'They paid me back'**
  String get theyPaidBack;

  /// No description provided for @theyPaidBackHint.
  ///
  /// In en, this message translates to:
  /// **'Record the money you received, into one of your accounts'**
  String get theyPaidBackHint;

  /// No description provided for @iPaidBack.
  ///
  /// In en, this message translates to:
  /// **'I paid them back'**
  String get iPaidBack;

  /// No description provided for @iPaidBackHint.
  ///
  /// In en, this message translates to:
  /// **'Record the money you gave, from one of your accounts'**
  String get iPaidBackHint;

  /// No description provided for @writeItOff.
  ///
  /// In en, this message translates to:
  /// **'Write it off'**
  String get writeItOff;

  /// No description provided for @writeItOffHint.
  ///
  /// In en, this message translates to:
  /// **'They won\'t pay it back. No account changes.'**
  String get writeItOffHint;

  /// No description provided for @theyLetItGo.
  ///
  /// In en, this message translates to:
  /// **'They let it go'**
  String get theyLetItGo;

  /// No description provided for @theyLetItGoHint.
  ///
  /// In en, this message translates to:
  /// **'You don\'t owe it any more. No account changes.'**
  String get theyLetItGoHint;

  /// No description provided for @writeOff.
  ///
  /// In en, this message translates to:
  /// **'Write off'**
  String get writeOff;

  /// No description provided for @writeOffBody.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t pay this back.'**
  String writeOffBody(String name);

  /// No description provided for @forgiveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} let it go. You don\'t owe this any more.'**
  String forgiveBody(String name);

  /// No description provided for @writeOffWhole.
  ///
  /// In en, this message translates to:
  /// **'The whole balance. Lower it for part of it.'**
  String get writeOffWhole;

  /// No description provided for @writeOffTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String writeOffTooMuch(String amount);

  /// No description provided for @writeOffNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your accounts stay as they are. This only closes what {name} owes you, and it isn\'t counted as spending.'**
  String writeOffNoAccounts(String name);

  /// No description provided for @forgiveNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your accounts stay as they are. It isn\'t counted as income.'**
  String get forgiveNoAccounts;

  /// No description provided for @writeOffAction.
  ///
  /// In en, this message translates to:
  /// **'Write off {amount}'**
  String writeOffAction(String amount);

  /// No description provided for @forgiveAction.
  ///
  /// In en, this message translates to:
  /// **'Mark {amount} forgiven'**
  String forgiveAction(String amount);

  /// No description provided for @writtenOff.
  ///
  /// In en, this message translates to:
  /// **'Written off'**
  String get writtenOff;

  /// No description provided for @forgiven.
  ///
  /// In en, this message translates to:
  /// **'Forgiven'**
  String get forgiven;

  /// No description provided for @writeOffDeleted.
  ///
  /// In en, this message translates to:
  /// **'Write-off deleted'**
  String get writeOffDeleted;

  /// No description provided for @forgivenToYou.
  ///
  /// In en, this message translates to:
  /// **'Forgiven to you'**
  String get forgivenToYou;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to update Kharcha'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Update to keep using Kharcha; everything you\'ve recorded stays on your phone.'**
  String get updateBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share Kharcha'**
  String get shareApp;

  /// No description provided for @shareAppHint.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend'**
  String get shareAppHint;

  /// No description provided for @shareAppText.
  ///
  /// In en, this message translates to:
  /// **'I keep track of my spending with Kharcha. It\'s free, works offline and has no ads: {link}'**
  String shareAppText(String link);

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate Kharcha'**
  String get rateApp;

  /// No description provided for @rateAppHint.
  ///
  /// In en, this message translates to:
  /// **'On Google Play'**
  String get rateAppHint;

  /// No description provided for @moreApps.
  ///
  /// In en, this message translates to:
  /// **'More apps from us'**
  String get moreApps;

  /// No description provided for @ratingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate Kharcha on Google Play?'**
  String get ratingTitle;

  /// No description provided for @ratingBody.
  ///
  /// In en, this message translates to:
  /// **'A rating helps other people find it. It takes a few seconds.'**
  String get ratingBody;

  /// No description provided for @ratingRate.
  ///
  /// In en, this message translates to:
  /// **'Rate it'**
  String get ratingRate;

  /// No description provided for @ratingLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get ratingLater;

  /// No description provided for @chooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get chooseMonth;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get moneyOut;

  /// No description provided for @accountBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accountBalance;

  /// No description provided for @moneyInThisMonth.
  ///
  /// In en, this message translates to:
  /// **'In this month'**
  String get moneyInThisMonth;

  /// No description provided for @budgetOf.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount}'**
  String budgetOf(String amount);

  /// No description provided for @noBudgetYet.
  ///
  /// In en, this message translates to:
  /// **'No budget this month'**
  String get noBudgetYet;

  /// No description provided for @noOverallBudget.
  ///
  /// In en, this message translates to:
  /// **'No overall budget'**
  String get noOverallBudget;

  /// No description provided for @leftThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} left this month'**
  String leftThisMonth(String amount);

  /// No description provided for @overThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} over this month'**
  String overThisMonth(String amount);

  /// No description provided for @openedAt.
  ///
  /// In en, this message translates to:
  /// **'Opened at {amount}'**
  String openedAt(String amount);

  /// No description provided for @backToThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Back to this month'**
  String get backToThisMonth;

  /// No description provided for @toPayDue.
  ///
  /// In en, this message translates to:
  /// **'{title} due {date}'**
  String toPayDue(String title, String date);

  /// No description provided for @toPayWasDue.
  ///
  /// In en, this message translates to:
  /// **'{title} was due {date}'**
  String toPayWasDue(String title, String date);

  /// No description provided for @moreToPay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 more} other{+{count} more}}'**
  String moreToPay(int count);

  /// No description provided for @toPayTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay'**
  String toPayTotal(String amount);

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @sortShortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortShortNewest;

  /// No description provided for @sortShortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortShortOldest;

  /// No description provided for @sortShortLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get sortShortLargest;

  /// No description provided for @sortShortSmallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get sortShortSmallest;

  /// No description provided for @splitCategories.
  ///
  /// In en, this message translates to:
  /// **'Split categories'**
  String get splitCategories;

  /// No description provided for @addCategoryLine.
  ///
  /// In en, this message translates to:
  /// **'Add a category'**
  String get addCategoryLine;

  /// No description provided for @leftToAssign.
  ///
  /// In en, this message translates to:
  /// **'{amount} left to assign'**
  String leftToAssign(String amount);

  /// No description provided for @overTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the total'**
  String overTotal(String amount);

  /// No description provided for @problemSplit.
  ///
  /// In en, this message translates to:
  /// **'The parts must add up to the total'**
  String get problemSplit;

  /// No description provided for @toPersonLink.
  ///
  /// In en, this message translates to:
  /// **'This is a person, not an account'**
  String get toPersonLink;

  /// No description provided for @toAccountLink.
  ///
  /// In en, this message translates to:
  /// **'This is an account, not a person'**
  String get toAccountLink;

  /// No description provided for @moveToPeople.
  ///
  /// In en, this message translates to:
  /// **'Move {name} to People'**
  String moveToPeople(String name);

  /// No description provided for @moveToAccounts.
  ///
  /// In en, this message translates to:
  /// **'Move {name} to Accounts'**
  String moveToAccounts(String name);

  /// No description provided for @moveToPeopleIntro.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves Accounts and joins People. Its entries become loans:'**
  String moveToPeopleIntro(String name);

  /// No description provided for @moveToPeopleJoins.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves Accounts and joins the {name} already in People. Its entries become loans:'**
  String moveToPeopleJoins(String name);

  /// No description provided for @moveToAccountsIntro.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves People and becomes an account. Their loans become transfers:'**
  String moveToAccountsIntro(String name);

  /// No description provided for @convertTransfersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transfer} other{{count} transfers}}'**
  String convertTransfersCount(int count);

  /// No description provided for @convertLoansWith.
  ///
  /// In en, this message translates to:
  /// **'loans with {name}'**
  String convertLoansWith(String name);

  /// No description provided for @convertStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting balance'**
  String get convertStarting;

  /// No description provided for @convertStartingOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s starting balance'**
  String convertStartingOf(String name);

  /// No description provided for @convertStartingAccount.
  ///
  /// In en, this message translates to:
  /// **'the account\'s starting balance'**
  String get convertStartingAccount;

  /// No description provided for @convertPaidByCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 paid by {name}} other{{count} paid by {name}}}'**
  String convertPaidByCount(int count, String name);

  /// No description provided for @convertBorrowedSpent.
  ///
  /// In en, this message translates to:
  /// **'borrowed, then spent'**
  String get convertBorrowedSpent;

  /// No description provided for @convertCorrectionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 correction} other{{count} corrections}}'**
  String convertCorrectionsCount(int count);

  /// No description provided for @convertWriteOffs.
  ///
  /// In en, this message translates to:
  /// **'write-offs'**
  String get convertWriteOffs;

  /// No description provided for @convertLoansCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 loan} other{{count} loans}}'**
  String convertLoansCount(int count);

  /// No description provided for @convertTransfersWith.
  ///
  /// In en, this message translates to:
  /// **'transfers with {name}'**
  String convertTransfersWith(String name);

  /// No description provided for @convertWriteOffsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 write-off} other{{count} write-offs}}'**
  String convertWriteOffsCount(int count);

  /// No description provided for @convertCorrections.
  ///
  /// In en, this message translates to:
  /// **'balance corrections'**
  String get convertCorrections;

  /// No description provided for @convertThroughTitle.
  ///
  /// In en, this message translates to:
  /// **'Record what {name} paid for you through:'**
  String convertThroughTitle(String name);

  /// No description provided for @convertThroughHint.
  ///
  /// In en, this message translates to:
  /// **'{account}\'s balance won\'t change: each is borrowed in, then spent.'**
  String convertThroughHint(String account);

  /// No description provided for @convertAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get convertAccountType;

  /// No description provided for @convertAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get convertAfter;

  /// No description provided for @personOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you {amount}'**
  String personOwesYou(String name, String amount);

  /// No description provided for @youOwePerson.
  ///
  /// In en, this message translates to:
  /// **'You owe {name} {amount}'**
  String youOwePerson(String name, String amount);

  /// No description provided for @personSettled.
  ///
  /// In en, this message translates to:
  /// **'{name} is settled'**
  String personSettled(String name);

  /// No description provided for @convertBackupNote.
  ///
  /// In en, this message translates to:
  /// **'A backup is saved on this phone first. Restore it to undo.'**
  String get convertBackupNote;

  /// No description provided for @convertBlockedRepeating.
  ///
  /// In en, this message translates to:
  /// **'Repeating entries use {name}. Change or stop them first, in More → Recurring.'**
  String convertBlockedRepeating(String name);

  /// No description provided for @convertBlockedCurrencies.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s amounts are in more than one currency, so this can\'t be done.'**
  String convertBlockedCurrencies(String name);

  /// No description provided for @convertBlockedNoThrough.
  ///
  /// In en, this message translates to:
  /// **'There\'s no other {currency} account to record what {name} paid through. Add one first.'**
  String convertBlockedNoThrough(String currency, String name);

  /// No description provided for @convertBlockedName.
  ///
  /// In en, this message translates to:
  /// **'An account called {name} already exists. Rename one of them first.'**
  String convertBlockedName(String name);

  /// No description provided for @convertDonePerson.
  ///
  /// In en, this message translates to:
  /// **'{name} is now in People'**
  String convertDonePerson(String name);

  /// No description provided for @convertDoneAccount.
  ///
  /// In en, this message translates to:
  /// **'{name} is now an account'**
  String convertDoneAccount(String name);

  /// No description provided for @convertFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t move it. Nothing was changed.'**
  String get convertFailed;

  /// No description provided for @betweenPeople.
  ///
  /// In en, this message translates to:
  /// **'Between people'**
  String get betweenPeople;

  /// No description provided for @transferChoose.
  ///
  /// In en, this message translates to:
  /// **'Account or person'**
  String get transferChoose;

  /// No description provided for @transferOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you {amount}'**
  String transferOwesYou(String amount);

  /// No description provided for @transferYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String transferYouOwe(String amount);

  /// No description provided for @transferLoanReceived.
  ///
  /// In en, this message translates to:
  /// **'Saved as a loan: {person} paid you {amount} into {account}'**
  String transferLoanReceived(String person, String amount, String account);

  /// No description provided for @transferLoanGiven.
  ///
  /// In en, this message translates to:
  /// **'Saved as a loan: you gave {person} {amount} from {account}'**
  String transferLoanGiven(String person, String amount, String account);

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swap;

  /// No description provided for @recordedThrough.
  ///
  /// In en, this message translates to:
  /// **'Recorded through'**
  String get recordedThrough;

  /// No description provided for @throughUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Recorded through {account}; its balance doesn\'t change.'**
  String throughUnchanged(String account);

  /// No description provided for @paidForYou.
  ///
  /// In en, this message translates to:
  /// **'{from} paid {to} for you'**
  String paidForYou(String from, String to);

  /// No description provided for @paidForYouAmount.
  ///
  /// In en, this message translates to:
  /// **'{from} paid {to} {amount} for you'**
  String paidForYouAmount(String from, String to, String amount);

  /// No description provided for @owesYouAmount.
  ///
  /// In en, this message translates to:
  /// **'owes you {amount}'**
  String owesYouAmount(String amount);

  /// No description provided for @youOweAmount.
  ///
  /// In en, this message translates to:
  /// **'you owe {amount}'**
  String youOweAmount(String amount);

  /// No description provided for @problemSamePerson.
  ///
  /// In en, this message translates to:
  /// **'Pick two different people'**
  String get problemSamePerson;

  /// No description provided for @paidForMe.
  ///
  /// In en, this message translates to:
  /// **'Paid {name} for me'**
  String paidForMe(String name);

  /// No description provided for @paidByForMe.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name} for me'**
  String paidByForMe(String name);

  /// No description provided for @deletePeopleTransferBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes both sides: {from} paying {to}.'**
  String deletePeopleTransferBody(String from, String to);

  /// No description provided for @splitPart.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String splitPart(int index, int count);

  /// No description provided for @splitAcross.
  ///
  /// In en, this message translates to:
  /// **'Split across {count} categories'**
  String splitAcross(int count);

  /// No description provided for @deleteSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the whole split?'**
  String get deleteSplitTitle;

  /// No description provided for @deleteSplitBody.
  ///
  /// In en, this message translates to:
  /// **'All {count} parts of this entry are deleted. You can undo it.'**
  String deleteSplitBody(int count);

  /// No description provided for @splitIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Each line needs a category and an amount'**
  String get splitIncomplete;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is ready'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Update Kharcha for the latest fixes and features. It downloads while you keep using the app.'**
  String get updateAvailableBody;

  /// No description provided for @updateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded'**
  String get updateDownloaded;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @languageNepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get languageNepali;

  /// No description provided for @languageBengali.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBengali;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share report'**
  String get shareReport;

  /// No description provided for @shareReportHint.
  ///
  /// In en, this message translates to:
  /// **'A PDF statement of everything with {name}'**
  String shareReportHint(String name);

  /// No description provided for @reportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reportPeriod;

  /// No description provided for @reportThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get reportThisWeek;

  /// No description provided for @reportThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get reportThisMonth;

  /// No description provided for @reportLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get reportLastMonth;

  /// No description provided for @reportLast3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get reportLast3Months;

  /// No description provided for @reportThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get reportThisYear;

  /// No description provided for @reportFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get reportFrom;

  /// No description provided for @reportTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get reportTo;

  /// No description provided for @reportYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name on the report (optional)'**
  String get reportYourName;

  /// No description provided for @reportEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String reportEntries(int count);

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdf;

  /// No description provided for @pdfStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get pdfStatement;

  /// No description provided for @pdfMadeOn.
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String pdfMadeOn(String date);

  /// No description provided for @pdfBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {me} and {name}'**
  String pdfBetween(String me, String name);

  /// No description provided for @pdfBroughtForward.
  ///
  /// In en, this message translates to:
  /// **'Brought forward'**
  String get pdfBroughtForward;

  /// No description provided for @pdfGivenTo.
  ///
  /// In en, this message translates to:
  /// **'Given to {name}'**
  String pdfGivenTo(String name);

  /// No description provided for @pdfReceivedFrom.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}'**
  String pdfReceivedFrom(String name);

  /// No description provided for @pdfDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get pdfDetails;

  /// No description provided for @pdfGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get pdfGiven;

  /// No description provided for @pdfReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get pdfReceived;

  /// No description provided for @pdfBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get pdfBalance;

  /// No description provided for @pdfOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you'**
  String pdfOwesYou(String name);

  /// No description provided for @pdfOwesMe.
  ///
  /// In en, this message translates to:
  /// **'{name} owes {me}'**
  String pdfOwesMe(String name, String me);

  /// No description provided for @pdfYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {name}'**
  String pdfYouOwe(String name);

  /// No description provided for @pdfMeOwes.
  ///
  /// In en, this message translates to:
  /// **'{me} owes {name}'**
  String pdfMeOwes(String me, String name);

  /// No description provided for @pdfMadeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with Kharcha'**
  String get pdfMadeWith;

  /// No description provided for @pdfPitch.
  ///
  /// In en, this message translates to:
  /// **'Free expense and loan tracker. Get it on Google Play.'**
  String get pdfPitch;

  /// No description provided for @pdfScan.
  ///
  /// In en, this message translates to:
  /// **'Scan to get Kharcha'**
  String get pdfScan;

  /// No description provided for @pdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pdfPage(int page, int total);

  /// No description provided for @shareAccountHint.
  ///
  /// In en, this message translates to:
  /// **'A PDF statement of {name}'**
  String shareAccountHint(String name);

  /// No description provided for @pdfAccountStatement.
  ///
  /// In en, this message translates to:
  /// **'Account statement'**
  String get pdfAccountStatement;

  /// No description provided for @pdfMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get pdfMoneyIn;

  /// No description provided for @pdfMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get pdfMoneyOut;

  /// No description provided for @closingBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get closingBalance;

  /// No description provided for @reportBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String reportBalance(String amount);

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// No description provided for @sendFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Ideas, problems, requests'**
  String get sendFeedbackHint;

  /// No description provided for @feedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Ideas, problems, anything. We read every message.'**
  String get feedbackIntro;

  /// No description provided for @feedbackIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackIdea;

  /// No description provided for @feedbackProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackProblem;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In en, this message translates to:
  /// **'What would make Kharcha better?'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackContact.
  ///
  /// In en, this message translates to:
  /// **'Email or WhatsApp, if you\'d like a reply (optional)'**
  String get feedbackContact;

  /// No description provided for @feedbackWhatsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent with the app version and your phone\'s system version, nothing else.'**
  String get feedbackWhatsSent;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackEmail.
  ///
  /// In en, this message translates to:
  /// **'Email us instead'**
  String get feedbackEmail;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Our reply will show in More → Your messages.'**
  String get feedbackThanks;

  /// No description provided for @feedbackQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved. It will send when you\'re online.'**
  String get feedbackQueued;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it. Try again, or email us.'**
  String get feedbackFailed;

  /// No description provided for @feedbackTooMany.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent a few messages already. Please try again a little later.'**
  String get feedbackTooMany;

  /// No description provided for @feedbackDuplicate.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already sent this message.'**
  String get feedbackDuplicate;

  /// No description provided for @yourMessages.
  ///
  /// In en, this message translates to:
  /// **'Your messages'**
  String get yourMessages;

  /// No description provided for @yourMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Replies from the Kharcha team'**
  String get yourMessagesHint;

  /// No description provided for @yourMessagesNew.
  ///
  /// In en, this message translates to:
  /// **'The team replied'**
  String get yourMessagesNew;

  /// No description provided for @kharchaTeam.
  ///
  /// In en, this message translates to:
  /// **'Kharcha team'**
  String get kharchaTeam;

  /// No description provided for @teamReplied.
  ///
  /// In en, this message translates to:
  /// **'The Kharcha team replied'**
  String get teamReplied;

  /// No description provided for @messageUpdated.
  ///
  /// In en, this message translates to:
  /// **'There\'s an update on your message'**
  String get messageUpdated;

  /// No description provided for @openMessages.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openMessages;

  /// No description provided for @messageYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get messageYou;

  /// No description provided for @stepSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get stepSent;

  /// No description provided for @stepSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get stepSeen;

  /// No description provided for @stepReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied'**
  String get stepReplied;

  /// No description provided for @stepFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get stepFixed;

  /// No description provided for @stepAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get stepAdded;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @stepClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get stepClosed;

  /// No description provided for @replyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyAction;

  /// No description provided for @replyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get replyHint;

  /// No description provided for @replyFull.
  ///
  /// In en, this message translates to:
  /// **'This conversation is full. Send a new message from Send feedback.'**
  String get replyFull;

  /// No description provided for @replyTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Please wait a few seconds before replying again.'**
  String get replyTooSoon;

  /// No description provided for @replyRefused.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your reply.'**
  String get replyRefused;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessages;

  /// No description provided for @noMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Send us an idea or a problem from More → Send feedback, and our replies will show here.'**
  String get noMessagesBody;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Kharcha feedback: {kind}'**
  String feedbackSubject(String kind);

  /// No description provided for @sendFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Send us this file'**
  String get sendFileTitle;

  /// No description provided for @sendFileBody.
  ///
  /// In en, this message translates to:
  /// **'So we can see why it didn\'t import and fix it. Only you decide; nothing is sent unless you tap Send.'**
  String get sendFileBody;

  /// No description provided for @sendFileAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendFileAction;

  /// No description provided for @sendFileConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this file to the Kharcha team?'**
  String get sendFileConfirmTitle;

  /// No description provided for @sendFileConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The file has your entries: names, amounts and notes. Only the Kharcha team can open it. We use it only to fix this import, and delete it once it\'s fixed. To have it deleted sooner, write to us from Send feedback.'**
  String get sendFileConfirmBody;

  /// No description provided for @sendFileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send file'**
  String get sendFileConfirm;

  /// No description provided for @sendFileSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendFileSending;

  /// No description provided for @sendFileSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. Thank you, we\'ll look at it and fix it in an update.'**
  String get sendFileSent;

  /// No description provided for @sendFileQueued.
  ///
  /// In en, this message translates to:
  /// **'It will be sent when you\'re online.'**
  String get sendFileQueued;

  /// No description provided for @sendFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too big to send here (over 4 MB). Email it to us instead.'**
  String get sendFileTooLarge;

  /// No description provided for @sendFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it. Check your internet and try again.'**
  String get sendFileFailed;

  /// No description provided for @importKharchaBackup.
  ///
  /// In en, this message translates to:
  /// **'This is a Kharcha backup. Backups are restored, not imported: restoring replaces what\'s in the app with the backup.'**
  String get importKharchaBackup;

  /// No description provided for @restoreThisBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup'**
  String get restoreThisBackup;

  /// No description provided for @logo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get logo;

  /// No description provided for @logoFromName.
  ///
  /// In en, this message translates to:
  /// **'From the name'**
  String get logoFromName;

  /// No description provided for @logoFromNameFound.
  ///
  /// In en, this message translates to:
  /// **'{bank} · from the name'**
  String logoFromNameFound(String bank);

  /// No description provided for @logoNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No bank in the name: choose one'**
  String get logoNoneFound;

  /// No description provided for @logoNone.
  ///
  /// In en, this message translates to:
  /// **'No logo'**
  String get logoNone;

  /// No description provided for @logoPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your picture'**
  String get logoPhoto;

  /// No description provided for @logoChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos'**
  String get logoChoosePhoto;

  /// No description provided for @logoOtherCountries.
  ///
  /// In en, this message translates to:
  /// **'Other countries'**
  String get logoOtherCountries;

  /// No description provided for @logoPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use that picture. Try another one.'**
  String get logoPhotoFailed;

  /// No description provided for @warranties.
  ///
  /// In en, this message translates to:
  /// **'Warranties'**
  String get warranties;

  /// No description provided for @warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warranty;

  /// No description provided for @warrantyNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get warrantyNone;

  /// No description provided for @warrantyMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String warrantyMonths(int count);

  /// No description provided for @warrantyYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String warrantyYears(int count);

  /// No description provided for @warrantyPickEnd.
  ///
  /// In en, this message translates to:
  /// **'Pick end date'**
  String get warrantyPickEnd;

  /// No description provided for @warrantyItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get warrantyItem;

  /// No description provided for @warrantyItemHint.
  ///
  /// In en, this message translates to:
  /// **'Fridge, phone, AC…'**
  String get warrantyItemHint;

  /// No description provided for @warrantyItemRequired.
  ///
  /// In en, this message translates to:
  /// **'Name the item'**
  String get warrantyItemRequired;

  /// No description provided for @warrantyEndsRemind.
  ///
  /// In en, this message translates to:
  /// **'Ends {date} · we\'ll remind you 30 and 7 days before'**
  String warrantyEndsRemind(String date);

  /// No description provided for @warrantyEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String warrantyEnds(String date);

  /// No description provided for @warrantyEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String warrantyEndedOn(String date);

  /// No description provided for @warrantyEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get warrantyEnded;

  /// No description provided for @warrantyEndsToday.
  ///
  /// In en, this message translates to:
  /// **'Ends today'**
  String get warrantyEndsToday;

  /// No description provided for @warrantyDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String warrantyDaysLeft(int count);

  /// No description provided for @warrantyEndingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get warrantyEndingSoon;

  /// No description provided for @warrantyActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get warrantyActive;

  /// No description provided for @warrantyUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String warrantyUntil(String date);

  /// No description provided for @addWarranty.
  ///
  /// In en, this message translates to:
  /// **'Add warranty'**
  String get addWarranty;

  /// No description provided for @editWarranty.
  ///
  /// In en, this message translates to:
  /// **'Edit warranty'**
  String get editWarranty;

  /// No description provided for @warrantyShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get warrantyShop;

  /// No description provided for @warrantyShopHint.
  ///
  /// In en, this message translates to:
  /// **'Where you bought it (optional)'**
  String get warrantyShopHint;

  /// No description provided for @warrantyBoughtOn.
  ///
  /// In en, this message translates to:
  /// **'Bought on'**
  String get warrantyBoughtOn;

  /// No description provided for @warrantyLength.
  ///
  /// In en, this message translates to:
  /// **'Warranty length'**
  String get warrantyLength;

  /// No description provided for @warrantyPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get warrantyPrice;

  /// No description provided for @warrantyPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get warrantyPhotos;

  /// No description provided for @warrantyPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'The slip and the warranty card'**
  String get warrantyPhotosHint;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @warrantiesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No warranties yet'**
  String get warrantiesEmptyTitle;

  /// No description provided for @warrantiesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Keep each warranty\'s end date and slip here, and we\'ll remind you before it ends. You can also add one to an expense under Add more.'**
  String get warrantiesEmptyBody;

  /// No description provided for @deleteWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this warranty?'**
  String get deleteWarrantyTitle;

  /// No description provided for @deleteWarrantyBody.
  ///
  /// In en, this message translates to:
  /// **'Its photos will be deleted too.'**
  String get deleteWarrantyBody;

  /// No description provided for @deleteLinkedWarrantyBody.
  ///
  /// In en, this message translates to:
  /// **'The expense and its receipts stay.'**
  String get deleteLinkedWarrantyBody;

  /// No description provided for @warrantyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Warranty deleted'**
  String get warrantyDeleted;

  /// No description provided for @warrantyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Warranty ends tomorrow} other{Warranty ends in {days} days}}'**
  String warrantyReminderTitle(int days);

  /// No description provided for @warrantyReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{item} · ends {date}'**
  String warrantyReminderBody(String item, String date);

  /// No description provided for @warrantyEndingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ending soon'**
  String warrantyEndingCount(int count);

  /// No description provided for @warrantyFromExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Photos come from the expense\'s receipts.'**
  String get warrantyFromExpenseHint;

  /// Home's edit mode, where sections are moved, hidden and added (DECISIONS #204); also its button.
  ///
  /// In en, this message translates to:
  /// **'Arrange Home'**
  String get arrangeHome;

  /// No description provided for @arrangeHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a section by its handle, or hide it'**
  String get arrangeHomeHint;

  /// No description provided for @homeHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get homeHide;

  /// Screen-reader label of a section's drag handle while arranging Home.
  ///
  /// In en, this message translates to:
  /// **'Move {section}'**
  String homeMove(String section);

  /// No description provided for @addToHome.
  ///
  /// In en, this message translates to:
  /// **'Add to Home'**
  String get addToHome;

  /// No description provided for @homeAllShown.
  ///
  /// In en, this message translates to:
  /// **'Everything is on Home.'**
  String get homeAllShown;

  /// Puts Home back to its standard sections.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get homeReset;

  /// No description provided for @homeSectionSummary.
  ///
  /// In en, this message translates to:
  /// **'Net worth card'**
  String get homeSectionSummary;

  /// No description provided for @homeSectionQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeSectionQuickActions;

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get spendingByCategory;

  /// No description provided for @warrantiesEndingSoon.
  ///
  /// In en, this message translates to:
  /// **'Warranties ending soon'**
  String get warrantiesEndingSoon;

  /// No description provided for @homeAboutSummary.
  ///
  /// In en, this message translates to:
  /// **'Net worth, money in and out, budget'**
  String get homeAboutSummary;

  /// No description provided for @homeAboutQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts to add an entry'**
  String get homeAboutQuickActions;

  /// No description provided for @homeAboutAccounts.
  ///
  /// In en, this message translates to:
  /// **'Every account and its balance'**
  String get homeAboutAccounts;

  /// No description provided for @homeAboutAttention.
  ///
  /// In en, this message translates to:
  /// **'Budgets near their limit, bills to pay, udhaar'**
  String get homeAboutAttention;

  /// No description provided for @homeAboutRecent.
  ///
  /// In en, this message translates to:
  /// **'Your latest entries'**
  String get homeAboutRecent;

  /// No description provided for @homeAboutSpending.
  ///
  /// In en, this message translates to:
  /// **'The month\'s spending, biggest first'**
  String get homeAboutSpending;

  /// No description provided for @homeAboutPeople.
  ///
  /// In en, this message translates to:
  /// **'Who owes you, whom you owe'**
  String get homeAboutPeople;

  /// Under 'Warranties ending soon' in Add to Home.
  ///
  /// In en, this message translates to:
  /// **'Ending within {days} days'**
  String homeAboutWarranties(int days);

  /// No description provided for @homeAboutToPay.
  ///
  /// In en, this message translates to:
  /// **'What\'s still to pay, soonest first'**
  String get homeAboutToPay;

  /// No description provided for @homeAboutRecurring.
  ///
  /// In en, this message translates to:
  /// **'The next repeating payments'**
  String get homeAboutRecurring;

  /// No description provided for @homeAboutBudgets.
  ///
  /// In en, this message translates to:
  /// **'Every category budget this month'**
  String get homeAboutBudgets;

  /// No description provided for @homeSectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here right now'**
  String get homeSectionEmpty;

  /// While arranging Home: opens the list of quick actions to show.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get quickActionsChoose;

  /// Under the quick actions list: the fewest allowed.
  ///
  /// In en, this message translates to:
  /// **'Keep at least {count}'**
  String quickActionsAtLeast(int count);

  /// On a section's drag handle while arranging Home; the section's own name is just below.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get homeMoveHandle;

  /// One spotlight on Arrange Home, shown once after updating to 1.1.1 (DECISIONS #204).
  ///
  /// In en, this message translates to:
  /// **'New: arrange Home your way'**
  String get arrangeIntroTitle;

  /// Under arrangeIntroTitle, and on the first-run tour's Arrange Home step.
  ///
  /// In en, this message translates to:
  /// **'Tap Arrange Home, or hold any section, to move sections, hide them, and add new ones like Spending, People and Warranties.'**
  String get arrangeIntroBody;

  /// Opens what the spotlight is about.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get tryIt;

  /// Button on an entry's page (#215): opens Add filled in from this entry, dated today.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// In the long-press menu on an entry: the same as duplicate, but it opens the Add screen first.
  ///
  /// In en, this message translates to:
  /// **'Duplicate…'**
  String get duplicateEllipsis;

  /// Under duplicateEllipsis in the long-press menu.
  ///
  /// In en, this message translates to:
  /// **'Opens a copy, to change the date or anything else first'**
  String get duplicateHint;

  /// Under the amount when the Add screen opened as a Duplicate; date is the original entry's day ("Today", "Wed, Dec 2").
  ///
  /// In en, this message translates to:
  /// **'A copy of the entry from {date}'**
  String duplicateNote(String date);

  /// Long-press menu on an entry: saves a copy dated now at once (#215).
  ///
  /// In en, this message translates to:
  /// **'Add again today'**
  String get addAgainToday;

  /// Under addAgainToday.
  ///
  /// In en, this message translates to:
  /// **'Saves a copy dated today; you can undo it'**
  String get addAgainTodayHint;

  /// Toast after Add again today, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Added again for today'**
  String get addedAgain;

  /// Settings → Appearance switch (#216): smaller entry rows. Off by default.
  ///
  /// In en, this message translates to:
  /// **'Compact lists'**
  String get compactLists;

  /// Under compactLists.
  ///
  /// In en, this message translates to:
  /// **'Smaller rows, so more entries fit on screen'**
  String get compactListsHint;

  /// Settings → Appearance (#226): how Home's summary card looks.
  ///
  /// In en, this message translates to:
  /// **'Home card'**
  String get homeCard;

  /// homeCard choice: today's brand-green card (the default).
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get homeCardGreen;

  /// homeCard choice: a deep green card with In and Out in columns.
  ///
  /// In en, this message translates to:
  /// **'Deep green'**
  String get homeCardDeep;

  /// Account page button: a new entry in this account.
  ///
  /// In en, this message translates to:
  /// **'Add to {account}'**
  String addToAccount(String account);

  /// Account page button when the account name is too long for addToAccount.
  ///
  /// In en, this message translates to:
  /// **'Add here'**
  String get addHere;

  /// Button beside the amount on Add/Edit entry (#219), and the title of the calculator sheet it opens.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculator;

  /// Main button of the calculator sheet: puts the answer into the amount. amount is formatted, e.g. "Rs 1,550".
  ///
  /// In en, this message translates to:
  /// **'Use {amount}'**
  String calculatorUse(String amount);

  /// Heading over the most-used currencies at the top of the currency picker (#221).
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get currencyCommon;

  /// Heading over every other currency in the currency picker, A–Z by code (#221).
  ///
  /// In en, this message translates to:
  /// **'All currencies'**
  String get currencyAll;

  /// Shown when the picked file can't be read (a cloud file not downloaded yet, etc.) on Import or Restore (#224).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that file. If it\'s in Google Drive or another app, download it to your phone first, then choose it again.'**
  String get fileNotOpened;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en', 'hi', 'ne', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ne':
      return AppLocalizationsNe();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

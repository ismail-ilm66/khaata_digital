/// What's new, newest first. Shown in More → About (spec 1.5 #2: an
/// in-app changelog shows the app is alive). Plain English; the app's
/// language for everything else.
const List<({String version, String date, List<String> notes})> changelog = [
  (
    version: '1.1.3',
    date: '2026-12',
    notes: [
      'Every country and every currency: search for yours by name in More → Settings, or when adding an account.',
      'Banks and wallets for 11 more countries: Uganda, Kenya, Tanzania, Nigeria, Egypt, Jordan, Afghanistan, Sri Lanka, the Philippines, Singapore and New Zealand.',
      'Import: Hysab Kytab\'s account-data export now reads every row, including dates written like 12 Dec 2024.',
      'A file that can\'t be opened (say, one still in Google Drive) now says what to do instead of closing the app.',
    ],
  ),
  (
    version: '1.1.2',
    date: '2026-12',
    notes: [
      'A calculator while adding: tap the calculator beside the amount to add up a bill (1,200 + 350), take a percentage off, or split a total, then Use puts the answer in the amount.',
      'Duplicate an entry: tap Duplicate on any entry to add it again with a new date, or hold an entry in a list and tap Add again today, for the same lunch, fare or bill in one tap.',
      'Filter Transactions by a tag, category or account and see what it adds up to, right above the list.',
      'Compact lists: turn it on in More → Settings to fit more entries on the screen.',
      'Fixed: going back from People, opened from Home, closed the app.',
      'Fixed: rows typed into an exported .xlsx in Excel or Google Sheets were skipped on import.',
      'Uganda Shillings (UGX) as a currency, for your home currency or any account.',
      'Transfer: From and To are rows you can swipe, with your accounts and your people, so most transfers take one tap each. The list button at the start of each row still opens everything, with balances and Add person.',
      'Categories in your own order: More → Categories → Sort → Your order, then drag Grocery, Fuel or any category to the top. Adding an entry follows your order.',
      'Hysab Kitab imports match your balances: rows its export left without a date are kept, dated like the row above and tagged Date missing so you can find them, and transfers no longer go missing between accounts that looked like people.',
      'A file with an amount of 0 or no account name now says so, instead of "couldn\'t read".',
      'Back while typing puts the keyboard away, instead of closing the screen.',
    ],
  ),
  (
    version: '1.1.1',
    date: '2026-12',
    notes: [
      'Arrange Home your way: hold any section, or tap Arrange Home at the bottom, then drag sections into your order, hide the ones you don\'t need, and add Spending by category, People, Warranties ending soon, To pay, Recurring or Budgets. You can choose the quick actions too.',
      'A clearer card on Home: a ring shows how much of your budget is used, and In and Out are easier to read.',
      'Warranties: add one to an expense under Add more, or on its own from More → Warranties for things you bought before. Keep the slip and card photos, see what ends soon, and get a reminder 30 and 7 days before a warranty ends.',
      'Cash, savings, cards and wallets without a bank logo now have colourful pictures of their own.',
      'Logos for more banks and wallets: Faysal Bank, Bank Al Habib, Habib Metro, NBP, Bank of Punjab, BankIslami, JS Bank, Zindigi, Soneri, UPaisa, National Savings and more.',
      'An account named your own way still finds its logo ("Meezan Salary", "HBL 2"), and the new Logo row in the account form lets you pick any bank\'s logo, none, or a photo of your own.',
      'Imports Hysab Kitab\'s account-data export (the file with summary, accounts and transactions sheets) and Money Manager exports with the right expense and income, and pairs transfers in files that aren\'t in date order.',
      'Fixed a crash at start on some phones, and a rare crash when tapping a button as its screen closed.',
    ],
  ),
  (
    version: '1.1.0',
    date: '2026-12',
    notes: [
      'Bank and wallet logos: find the right account at a glance on Home, Accounts and Add account.',
      'See our replies: More → Your messages shows each message you sent, whether we\'ve seen it, replied or fixed it, and lets you reply. A dot appears when we answer.',
      'Imports more files: Excel files from other tools, a zip with spreadsheets inside, and CSVs with dates like 24-Dec-2024 or amounts like Rs. 1,500. A password-protected file now says so.',
      'When a file doesn\'t import, you can send it to us, only if you agree, so we can fix it.',
      'An account a month at a time: on its page, swipe or use the arrows to see any month\'s closing balance, what it opened at, its money in and out, and only that month\'s entries.',
      'Accounts on Home scroll in a row again, so your recent entries stay in view; the button beside Accounts switches to a grid and remembers.',
      'Fits small phones and large text: buttons and amounts no longer get cut off in portrait, Save buttons stay above the navigation bar, and Add account shows every bank whole.',
    ],
  ),
  (
    version: '1.0.11',
    date: '2026-12',
    notes: [
      'Share an account\'s statement as a PDF, for any period.',
      'Transfer money between a person and an account, or between people, from Transfer.',
      'Add a person straight from Add account.',
      'Net worth can count what people owe you and what you owe them: turn on Include loans under the total on Accounts.',
      'Swipe the green card on Home to see how last month closed, and the months before.',
      'Home shows every account and its balance at a glance, no scrolling.',
      'Erase all data, under Backup & data, to start fresh before importing again.',
      'Imports newer Hysab Kitab exports. When a file doesn\'t fully import, the app tells us why (never your entries), so we can fix it.',
      'More apps from us, at the end of More.',
      'Fixed a crash when Choose file was tapped twice.',
      'Send feedback from More: ideas, problems, anything. The privacy policy now covers it.',
    ],
  ),
  (
    version: '1.0.10',
    date: '2026-12',
    notes: [
      'Share a person\'s hisab as a PDF: pick a period, add your name, send it on WhatsApp.',
      'Hindi, Nepali and Bengali.',
      'Banks and wallets for Nepal and Iraq.',
    ],
  ),
  (
    version: '1.0.1',
    date: '2026-10',
    notes: [
      'To pay: keep a list of what you still have to pay, and pay it in one tap.',
      'Accounts you use most come first, or keep your own order.',
      'Search when choosing a person or category.',
      'An Investment category for expenses.',
      'Hide balances on Accounts and People too.',
    ],
  ),
  (
    version: '1.0.0',
    date: '2026-10',
    notes: [
      'Add an expense in a few taps, offline, with no sign-up.',
      'Accounts, budgets on your pay cycle, udhaar and recurring bills.',
      'Reports for any period, with Excel and CSV export.',
      'Import from Hysab Kytab, and backups to a file or your Google Drive.',
      'App lock with a PIN or your fingerprint or face.',
    ],
  ),
];

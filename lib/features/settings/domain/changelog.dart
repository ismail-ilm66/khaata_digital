/// What's new, newest first. Shown in More → About (spec 1.5 #2: an
/// in-app changelog shows the app is alive). Plain English; the app's
/// language for everything else.
const List<({String version, String date, List<String> notes})> changelog = [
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

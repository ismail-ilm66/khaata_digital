# Kharcha privacy policy

Effective 25 December 2026.

Kharcha is a personal expense tracker. It is built so that your financial records stay with you.

## The short version

- You don't need an account. There is no sign-up and no login.
- Everything you record stays on your phone.
- Kharcha has no ads, and no tracking for advertising.
- To find and fix problems, Kharcha sends anonymous usage and crash reports to Google Firebase. They never contain your amounts, notes or names.
- Your records never leave your phone unless you choose to back them up, export or share them, or send us a message.

## What Kharcha stores, and where

Your accounts, entries, budgets, people and the loans with them, categories, warranties, settings, and receipt and warranty photos are stored in Kharcha's private storage on your phone. We, the makers of Kharcha, never receive them.

If you turn on app lock, your PIN is stored only as a one-way, salted hash on your phone. Fingerprint and face unlock are handled entirely by your phone's operating system; Kharcha only learns whether the check passed.

## Usage and crash reports

Kharcha uses Google Firebase Analytics and Firebase Crashlytics to learn which screens and features are used and to fix crashes. They send:

- which screens you open and which features you use (for example "added an expense", "made a backup"), without any amounts, notes or names;
- how you use them, never what you wrote: for example how many seconds adding an entry took and whether it had a note or a receipt (not the note or the photo), or which months you looked back at;
- the settings you choose, such as the app's language, theme, home currency and country, and whether app lock, backups and reminders are on (never your PIN, the name you put on statements or your Google account);
- rough sizes of what you've recorded, such as "10–49 entries" or "2–3 accounts", and milestones such as your first entry, with how many days after installing it came;
- crash reports: what went wrong in the app's code when it crashed or failed;
- your device model, operating system and app version, and your approximate country, which Google works out from the network;
- a random identifier for this installation of Kharcha (not your name, email, phone number or advertising ID).

To check whether your version of Kharcha is still supported, the app also asks Firebase Remote Config for the oldest version allowed; that request carries the same random identifier and nothing else about you.

They never send your amounts, notes, names of people, accounts or categories, receipt or warranty photos, contacts or backups. Kharcha does not collect the advertising ID and does not use this data for ads.

Google processes this data for us as a service provider, under the [Firebase terms](https://firebase.google.com/terms) and [Google's privacy policy](https://policies.google.com/privacy). Usage data is kept for 14 months, crash reports for 90 days.

To have this data deleted, use **More → About → Contact us**: the email's technical report includes the random identifier, which is all we need to find and delete it.

## When your records leave your phone

Only when you choose to:

- **Backup to a file.** The backup file goes wherever you save it. You can protect it with a passphrase (AES-256 encryption); without the passphrase, nobody, including us, can open it, and a forgotten passphrase can't be recovered.
- **Google Drive backup.** If you connect Google Drive, Kharcha signs in with Google and stores backups in a "Kharcha Backups" folder in your own Drive. It asks only for access to the files it creates, so it can't see anything else in your Drive. Google's privacy policy applies to your Google account and Drive.
- **Export and share.** Excel and CSV exports, and the PDF statements of a person or an account, go wherever you save or share them.
- **Contact us.** If you email us from the app, the email includes a short technical report: the app version, whether the database passed its health check, the date of your last backup, your phone's operating system version and the random identifier used for usage reports. It contains no amounts, names or notes, and you can read it before sending.
- **Send feedback.** If you send us a message from **More → Send feedback**, it is stored in Google Firebase (Cloud Firestore) with: the kind of message (idea, problem or other), what you wrote, the email or WhatsApp number you add if you'd like a reply, the app version, your phone's operating system version, the app's language and the country you chose in Kharcha. It isn't linked to the random identifier for usage reports. Only we can read it. Don't include amounts or other people's details unless you want us to see them. To have a message deleted, ask us using **Contact us**.
- **Replies to your messages.** Our replies, and any you write back from **More → Your messages**, are stored with the message. Each message also carries a random key made by the app for your messages. It isn't linked to you or to usage reports, and we use it only to stop someone sending abuse or spam. The app remembers which messages you sent so it can show where each stands. Once a day, while a conversation is open, it checks for a new reply and shows a notification. It reads only your own messages and stops checking 60 days after the last activity. Your list of messages is included in your backups.

- **Import problems.** If a file you import can't be read in full, Kharcha sends us a short report so we can support that file: what went wrong and at which step, the file type, its sheet and column names, how many rows it had and how many were read or skipped, the app version, your phone's operating system version, the app's language and your country setting. It never includes your entries, amounts, names, notes or the file itself. It is stored in Google Firebase (Cloud Firestore) and only we can read it.
- **A file you choose to send.** When a file doesn't import, Kharcha offers to send that file to us so we can fix the problem. Nothing is sent unless you tap Send and then agree again on a screen that tells you the file holds your entries. The file is stored in Google Firebase (Cloud Firestore), only we can open it, we use it only to fix that import, and we delete it once the fix is out. To have it deleted sooner, write to us from **More → Send feedback** or by email.

## Permissions

- **Camera and photos:** only when you attach a receipt or a photo of a warranty.
- **Notifications:** only for bill reminders you turn on, and before a warranty you added ends.
- **Fingerprint or face:** only if you turn them on for app lock.
- **Internet:** for Google Drive backup, usage and crash reports, feedback you send, import problem reports and files you choose to send, listing our other apps on More, and checking that your version is still supported.
- **Files:** only through the system's own file picker, when you import, export, back up or restore.

## Deleting your data

Uninstalling Kharcha, or clearing its data, deletes everything it stored on your phone. Backup files you saved, and backups in your Google Drive, stay where you put them until you delete them. Usage data is deleted after 14 months and crash reports after 90 days, or sooner if you ask us (see "Usage and crash reports").

## Children

Kharcha is not directed at children under 13.

## Changes

If this policy changes, the new version will be published here with a new effective date, and the app's "What's new" notes will mention it.

## Contact

Questions about privacy: use **More → About → Contact us** in the app, or email the address published on Kharcha's Google Play listing.

# Kharcha analytics: tracking plan

What the app reports to Google Analytics (Firebase), the questions each
report answers, and how to set up and read GA4. DECISIONS #153 (privacy)
and #196 (this plan).

Property: **Kharcha – GA4 property 565954246** (Firebase project
kharcha-app-82fd3). Reports are sent from release builds only.

## Rules

1. **Kind, never content.** Allowed: what kind of thing happened, a choice
   from a fixed list, a rough size ("10-49"), a duration in seconds, yes/no.
   Never: amounts, notes, places, tags, names of people/accounts/categories,
   record ids, typed text, file names, emails, PINs.
2. **One place.** Everything goes through `Telemetry`
   (`lib/core/telemetry/telemetry.dart`). Settings are reported from
   `SettingsRepositoryImpl.write`, using the list in `setting_report.dart`.
   A setting that isn't listed there is never reported.
3. **Names.** Events and params are snake_case, at most 40 characters.
   String values are at most 100 characters. User properties are at most 24
   characters for the name and 36 for the value. Don't use GA's reserved
   names (`first_open`, `session_start`, `screen_view`, the `firebase_`,
   `google_` and `ga_` prefixes…).
4. **New event checklist:**
   - add it to this file;
   - add a test that checks no content is sent;
   - register each new param as a custom dimension in GA (below), or GA
     won't show it.

## What GA collects by itself

`first_open`, `session_start`, `user_engagement` (time in the foreground),
`app_update`, `os_update`, `app_remove`, plus device, OS, app version,
language and country (from the network). Each `screen_view` also carries
`firebase_previous_screen`, so paths between screens come for free.

## Screens

Every page is a `screen_view`:
- **screen name** = its route template (`/account/:id`, never an id);
- **screen class** = a readable name (`Account`).

Use the **"Page title and screen class"** dimension in GA. The default
shows "MainActivity" for older versions.

Sheets that matter are also counted as screens while open, so time spent
in them isn't credited to the page underneath:
- screen name `sheet/<name>`, class `Sheet: <Name>`;
- the sheets: `add_account`, `to_pay_form`, `share_statement`, `export`,
  `feedback`, `rating_prompt`, `update_offer`, `biometric_offer`,
  `split_bill`, `repeat`, `write_off`, `expense_warranty`, `warranty_form`,
  `calculator`;
- when a sheet closes, the page is reported again.

| Screen class | Route |
|---|---|
| Home, Transactions, Reports, More | the four tabs |
| Add entry / Edit entry / Entry | `/add`, `/edit/:id`, `/entry/:id` |
| Accounts / Account / Account form | `/accounts`, `/account/:id`, `/accounts/form` |
| People / Person | `/people`, `/people/:id` |
| Budgets, Recurring, To pay, Search, Entries list | … |
| Warranties / Warranty | `/warranties`, `/warranties/:id` |
| Backup, Restore, Import, Settings, App lock, Categories, About, Privacy | … |
| Welcome | `/welcome` (first run) |

## Events

### New-user journey

| Event | Params | Answers |
|---|---|---|
| `onboarding_step` | `step` (1–3), `name` (promise, setup, extras) | Which welcome pages are seen |
| `onboarding_done` | `how` (finished / skipped), `step` (furthest page) | Where people skip |
| `home_tour` | `how` (finished / skipped), `replay` (yes / no) | Does the Home tour get finished; is it replayed |
| `first_entry`, `entries_10`, `entries_50`, `entries_100`, `entries_500` | `days_since_install` | Activation, and how long it takes |
| `second_account`, `first_person`, `first_budget`, `first_recurring`, `first_to_pay` | `days_since_install` | Which features new users discover, and when |

Milestones fire once per phone, at the moment they're reached. Existing
users updating, imports and restores are noted quietly, so the numbers
mean "did it in the app".

### Core actions

| Event | Params | Answers |
|---|---|---|
| `entry_added` / `entry_edited` | `type` (expense, income, transfer, udhaar…), `seconds` (open → save), `has_note`, `has_receipt`, `has_tags`, `backdated` (yes / no), `repeat` (frequency), `split` (categories), `between` (people, person_account), `via` (reminder; duplicate: Add opened from Duplicate; add_again: saved from a row's long-press, no editor) | What people record, how fast, which fields they use |
| `quick_action` | `tile` | Which Home shortcuts earn their place |
| `home_arrange` | `step` (open, move, hide, add, actions, reset) | Do people arrange Home, and what they change |
| `arrange_intro` | `how` (tried / not_now) | Does the one-time Arrange Home spotlight get tried |
| `account_added` | `type` (bank, wallet, cash…), `currency` | Account mix; multi-currency use |
| `person_added` | `starting_balance` (yes / no) | Udhaar adoption |
| `budget_set` | `scope` (overall / category), `new` | Budget adoption |
| `to_pay_added` | `remind` | To pay adoption |
| `warranty_added` | `source` (expense / standalone) | Warranty adoption; from Add more or More → Warranties |
| `convert` | `to` (person / account) | Moving between people and accounts |

### Looking at data

| Event | Params | Answers |
|---|---|---|
| `month_changed` | `where` (home, account, transactions), `how` (swipe, arrow, pick, all_time, back_to_now) | Do people look back; swipe or arrows |
| `filter_used` | `kind` (all, expenses, income, udhaar, transfers) | Which filters matter |
| `sort_used` | `how` | Sorting |
| `report_used` | `action` (period, step, filters, show, open), `value` | How Reports is explored |
| `balances_toggled` | `to` (shown / hidden) | Is the eye used |
| `home_accounts_layout` | `to` (row / grid) | Which layout people prefer |
| `statement_shared` | `of` (person / account), `period`, `via` (share / save) | PDF statements |
| `export` | `format`, `scope` | Exports |

### Data, settings and growth

| Event | Params | Answers |
|---|---|---|
| `setting_changed` | `setting` (storage key, e.g. `theme`, `locale`, `currency_code`), `value` | Which settings people change, to what |
| `import` | `format` (hysabKytab, mapped…), `size` (entries imported, as a bucket) | Migration from Hysab Kytab |
| `backup` / `restore` / `data_erased` | `to`, `encrypted` | Backup habits |
| `file_not_opened` | `code` (the picker's error, e.g. unknown_path; `read`) | A picked file couldn't be read on Import or Restore (#224) |
| `reminder_opened` | `kind` (… `warranty`), `nudge` | Do reminders bring people back |
| `notification_permission` | `granted`, `where` | Permission rate |
| `rating_prompt`, `update_prompt` | `choice` | Prompt responses |
| `rate_from_more`, `share_app`, `promo_open` (`app`), `feedback_sent` (`kind`, `result`) | | Growth actions |

## User properties

These describe each user, for comparing groups. They're set on every start
and resume, and when the setting changes.

| Property | Values |
|---|---|
| `app_language` | en, ur, hi, ne, bn |
| `home_currency` | PKR, INR… |
| `home_country` | PK, IN… or auto (the bank list's country, not GA's geo Country) |
| `theme` | system, light, dark |
| `month_start` | 1–28 (salary date) |
| `hide_balances`, `app_lock`, `auto_backup`, `daily_reminder`, `net_worth_loans`, `compact_lists` | true / false |
| `drive_backup` | connected / disconnected |
| `accounts_layout` | row / grid |
| `entries` | 0, 1-9, 10-49, 50-199, 200-999, 1000+ |
| `accounts` | 1, 2-3, 4-6, 7+ |
| `people` | 0, 1-4, 5-19, 20+ |
| `currencies` | 1, 2+ |
| `uses_budgets`, `uses_recurring`, `uses_to_pay` | yes / no |
| `install_age` | day 0, week 1, month 1, months 2-3, months 4+ |
| `imported_from` | set after an import: hysabKytab, mapped… |

## GA4 setup (once)

**1. Data retention → 14 months.** Admin → Data collection and
modification → Data retention → Event data retention → 14 months. The
default of 2 months caps every exploration at 2 months. The privacy policy
already says 14.

**2. Custom dimensions, Event scope.** These are the ones still missing
(the first 20 were added on 25 December 2026):
`setting`, `value`, `step`, `name`, `action`, `has_note`, `has_receipt`,
`has_tags`, `backdated`, `repeat`, `replay`, `currency`, `size`,
`split`, `between`.

**3. Custom dimensions, User scope.** One per user property above:
`app_language`, `home_currency`, `home_country`, `theme`, `month_start`,
`hide_balances`, `app_lock`, `auto_backup`, `daily_reminder`,
`net_worth_loans`, `drive_backup`, `accounts_layout`, `entries`,
`accounts`, `people`, `currencies`, `uses_budgets`, `uses_recurring`,
`uses_to_pay`, `install_age`, `imported_from`, `compact_lists`. That's
22 of the 25 allowed.

**4. Custom metrics** (Admin → Custom definitions → Custom metrics):

| Name | Param | Unit |
|---|---|---|
| Seconds to add | `seconds` | Seconds |
| Days since install | `days_since_install` | Standard |

**5. Key events** (Admin → Events → mark as key event): `first_entry`,
`entries_10`, `onboarding_done`. They then appear in the acquisition and
retention reports.

**6. Audiences** (Admin → Audiences), for comparing groups now and for
ads targeting later:
- **New users, week 1:** `install_age` = day 0 or week 1;
- **Activated:** triggered `entries_10`;
- **Power users:** `entries` = 200-999 or 1000+;
- **Hysab Kytab movers:** `imported_from` = hysabKytab;
- **Didn't start:** `first_open` in the last 7 days but no `first_entry`.

**7. BigQuery export (free; recommended).** Admin → Product links →
BigQuery → daily export. It keeps raw events beyond GA's limits and lets
you answer anything later with SQL. Turn it on now so history builds up.

## Admin Insights (setup)

The admin's **Insights** page (`admin-web/`, DECISIONS #220 and #222) reads
GA4 straight from the browser, with the admin's own Google account and a
read-only token. Nothing runs on a server. To make it work, once:

**1. Turn on the Google Analytics Data API.** Google Cloud console,
project **kharcha-app-82fd3** (the Firebase project; its OAuth client is
the one asking): APIs & Services → Library → "Google Analytics Data API"
→ Enable. Until then the tab says the API is off and links here:
<https://console.cloud.google.com/apis/library/analyticsdata.googleapis.com?project=kharcha-app-82fd3>.

**2. Give the admin's Google account access to the property.** Google
Analytics → Admin → Property access management (property 565954246) →
add the account that signs in to the admin, role **Viewer**. Without it
the tab says the account can't read the property.

**3. The "unverified app" warning.** Connect Google Analytics asks Google
for `https://www.googleapis.com/auth/analytics.readonly`, a sensitive
scope, and the Firebase OAuth app isn't verified for it. The first time,
each admin account sees "Google hasn't verified this app": choose
Advanced → Go to kharcha-app-82fd3.firebaseapp.com, then allow "See and
download your Google Analytics data" (leave it ticked; without it the tab
says access wasn't given). Verification isn't needed for a few admin
accounts. If the OAuth consent screen (Google Auth Platform → Audience)
is in **Testing**, add each admin account as a test user.

The token lasts about an hour and is kept in the browser tab's session
only; after that the tab offers Reconnect. Signing out forgets it.

**4. Custom dimensions it uses.** `via` (on `entry_added`, for How entries
are added) and `format` (on `import`, for Imports), both Event scope.
They're not on the missing list above, so they should be among the 20
registered on 25 December. If either isn't, its panel says so and names
the parameter to register; numbers start from the day it's registered.

**5. Crashes.** Crash-free users and crash-affected users come from
Crashlytics' events in GA4, which Firebase sends when Analytics is on.
A list of crashes by issue needs the **Crashlytics → BigQuery** link
(optional): Firebase console → Project settings → Integrations → BigQuery
→ Link, and tick Crashlytics. The tab doesn't read BigQuery yet; it links
to the Crashlytics page instead.

**What each panel asks GA4.** Every range is whole days ending yesterday,
against the same number of days before. Each range costs two
`batchRunReports` calls (eight reports), kept for 15 minutes.

| Panel | Metrics | Dimensions / filter |
|---|---|---|
| Active users, New installs, Crash-free users | `activeUsers`, `newUsers`, `crashFreeUsersRate`, `crashAffectedUsers` | two date ranges |
| Daily active users (and the KPI sparklines) | `activeUsers`, `newUsers` | `nthDay`, `date`, two date ranges |
| Versions in use | `activeUsers` | `appVersion`, last 7 days |
| How entries are added | `eventCount`; `screenPageViews` | `customEvent:via`, eventName = `entry_added`; `unifiedScreenName` = `sheet/calculator` |
| Imports | `eventCount` | `customEvent:format`, eventName = `import` (problems: Firestore `importIssues`) |
| Crashes | `activeUsers`, `crashAffectedUsers`, `crashFreeUsersRate` | `appVersion` |
| "GA4 data up to" | `eventCount` | latest `dateHour` |

## Reading it: recipes

**Which screens get used, and for how long.** Reports → Engagement → Pages
and screens. Set the dimension to "Page title and screen class". Look at
Views, Views per active user and Average engagement time per active user.
Sheets appear as "Sheet: …".

**How a new user goes through the app.** Explore → Path exploration.
Start from the `first_open` event, show the next screens and events, and
filter to `install_age` = day 0. You'll see the real order: Welcome →
Home → Add entry → …

**Onboarding funnel.** Explore → Funnel exploration, steps:
1. `first_open`
2. `onboarding_step` step=1
3. `onboarding_done`
4. `screen_view` screen=`/add`
5. `first_entry`
6. `entries_10`

Make it an open funnel. Break it down by `app_language` or the
`onboarding_done` `how` param. The biggest drop is the first thing to fix.

**Time to activate.** On the `first_entry` event, look at the average of
the Days since install metric. Compare by `app_language` or by
`imported_from`.

**Do people stay.** Reports → Retention, then Explore → Cohort exploration
with the return criterion `entry_added`, weekly. Compare the Activated
audience with everyone.

**Feature adoption.** Reports → Engagement → Events, and click an event.
Its params appear as cards. Or use the user properties `uses_budgets` etc.
in any report's comparison.

**Settings people choose.** `setting_changed`, broken down by `setting`
and `value`. Or the user property cards (theme, language).

**How fast entry is.** On `entry_added`, the average of Seconds to add,
broken down by `type` and `has_note`.

## Ads: what to look at before adding them

Ads earn per impression, but annoy most where people are working. Use the
data to find screens people *read* (long engagement, many views) and keep
ads away from where they *write*.

- **Candidates (reading):** Reports, Transactions, an Account's page, a
  Person's page. Check engagement time and views per user for each in
  Pages and screens. Lists suit a native ad between rows. Reports suits a
  banner under the charts.
- **Never during entry:** `/add`, `/edit/:id` and the sheets. The
  `seconds` metric shows how short and focused that flow is. An
  interstitial (full-screen ad) at most *after* a save, rarely, e.g. after
  the 5th entry of a day.
- **Protect activation:** no ads before `entries_10`, or in week 1
  (`install_age`). The funnel above tells you how fragile those first days
  are.
- **Rewarded ads:** valuable one-off actions like `statement_shared` and
  `export` could unlock with a rewarded ad. Their event counts show how
  often that would happen.
- **Measure the effect:**
  - roll ads out through Remote Config to part of users with Firebase A/B
    Testing;
  - compare retention (cohorts), `entry_added` per user and `app_remove`;
  - link AdMob to Firebase so ad revenue lands in the same reports.
- **Before ads ship:**
  - the privacy policy ("Kharcha has no ads, and no tracking for
    advertising") and the Play Data safety form must change;
  - AdMob uses the advertising ID, so the AD_ID permission and a consent
    flow (UMP) for the EEA/UK are needed.

## Checking events live (DebugView)

Reports are off in debug builds. To see events as they happen:

1. Install a release build on a test phone: `flutter run --release`.
2. Run `adb shell setprop debug.firebase.analytics.app com.expensetracker.kharcha`.
3. Open GA → Admin → DebugView.
4. When done, run `adb shell setprop debug.firebase.analytics.app .none.`

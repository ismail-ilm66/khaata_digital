# Backlog

Ideas and feedback we haven't built yet, for when there's time. Newest asks
first within each group. When one ships, delete it here and give it a row in
DECISIONS.md. Feedback ids are the first six characters of the Firestore
`feedback` document (admin → Feedback).

Effort: **S** about an hour or two · **M** half a day to a day · **L** several days.

## Asked for by users

| What | Who asked | Effort | Notes |
|---|---|---|---|
| **Currency choice on Reports** | 86ltRT, 30 Dec (1.1.3): "only showing PKR and I can't change it to SAR"; also TjZPC9, 28 Dec | M | Reports add everything up in the home currency. A currency picker (only the currencies the user has accounts in) above the period; each currency on its own, never converted. |
| **Month / Year / All on an account's page** | gngFgM, 30 Dec (1.1.3), point 1 | M | Reports and People have the period choice; an account only steps month by month (#193). Reuse Reports' period picker beside `MonthSwipe`. |
| **Category breakdown per account, and per tag** | IbBdic, 29 Dec: "see expenses or income of any tag" | M–L | The Reports page, filtered to one account or one tag. Could be a filter on Reports rather than a new page. |
| **"It's lagging now"** | jSXTvT, 30 Dec (1.1.2+23) | ? | No detail. Asked which screen and roughly how many entries. Check against a large import (8,000+ rows) on a slow phone: Home, the Transactions list, Reports. |
| **Templates, or learn and autofill** | 8xJHBi, 27 Dec: "templates for similar expenses, or the app learns and autofills the category" | M | Duplicate (#215) and frequent categories cover some of it. Next step: suggest the category from the note as it's typed (most-used category for that note). |
| **What's left of a budget while adding** | YUgtcl, 27 Dec: "the left over value of budget is not shown; in Hysab Kitab it is" | S | Replied that it's noted. When a budgeted category is picked in Add, show "Rs X left this month" under it. |
| **Pick the app's colour** | iRVJe8, 28 Dec: "default is green but maybe we can select the color of our choice" | M–L | An accent choice (4–6 colours). Income green must stay green; only the brand accent changes. Home card styles (#226) are a first step. |
| **Travel mode** | bt6HfI, 24 Dec: "set the currency and its average rate, add expenses in euro, converted to local currency" | L | Partly possible today with a second-currency account. A real travel mode: a trip currency and rate, amounts typed in it and saved in the account's currency with the rate in the note. |
| **Investments: mutual funds and PSX** | yz7PNP, 24 Dec | L | Savings accounts exist. Holdings with prices would need live data; start with manual values per holding, maybe. |
| **PDF of the Transactions list** | Screenshot email, 30 Dec: "Export option here… csv and pdf" (Excel and CSV shipped in #228) | M | The statement PDF assumes one account or person with a running balance. A list PDF needs its own layout: date, title, account, amount, totals per currency, no running balance. Add PDF as a third format in the Export sheet. |
| **More account logos** | Email, 30 Dec: "Pocket Money" | S | Left out in #227 because "Pocket Money" is an ordinary phrase someone's allowance account could be named. Revisit if more people ask, maybe matching only the exact name. |

## Our own follow-ups

| What | Why | Effort |
|---|---|---|
| **Get a sample of Hysab Kytab's older export** (an `Event` column, the ACTIVITIES sheet alone) | #227 guesses that it writes each transfer as one row. Check the next import reports (`cat`, `desc`, `named` counts) and, if a user will share one, test against a real file. | S |
| **Mark the import issues fixed in #223 and #227 as done** | Admin → Import issues; needs the owner's go-ahead. | S |
| **Reply to feedback threads** | 0MIaNB, 86ltRT, IbBdic, gTldlY (the calculator is in 1.1.2+26 and later: "please update"), gngFgM, jSXTvT. | S |

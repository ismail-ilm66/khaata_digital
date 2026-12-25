# Replying to feedback (DECISIONS #197)

Users see your replies in the app, under **More → Your messages**. Each
message is a card with a progress line: Sent → Seen → Replied → Fixed /
Added / Done. They get a notification when you reply, and they can answer
back. You reply from the admin panel (https://kharcha-app-82fd3.web.app).

## Data (Firestore)

### `feedback/{id}`: one message and its status

The app chooses the id (Firestore's random 20-character id) and keeps it
on the phone, in the `feedback_threads` setting. That setting goes into
backups, so conversations move with a restore.

| Field | Written by | Notes |
|---|---|---|
| `kind`, `text`, `contact`, `appVersion`, `system`, `language`, `country`, `createdAt` | app, on create | As before (#182) |
| `sender` | app, on create | Random per-install key (22 chars), only for blocking. Not the analytics id. Missing on messages from older versions. |
| `userCount` | app, with each reply | How many replies the user has written: 1…20. Absent = 0. |
| `lastUserAt` | app, with each reply | `request.time` |
| `status` | admin | Absent = new; `seen`; `replied` |
| `seenAt` | admin | Set the first time the message is opened in the panel |
| `lastTeamAt`, `teamCount` | admin, with each reply | |
| `done`, `resolution` | admin | `done: true` with `resolution` `fixed`, `added` or `closed`. Pending again: `done: false`, `resolution` removed. |

### `feedback/{id}/messages/{mid}`: the conversation after the first message

| From | id | Fields |
|---|---|---|
| user | `u1`, `u2`, … (= the new `userCount`) | `from: 'user'`, `text` (1–1000), `createdAt: request.time` |
| team | automatic | `from: 'team'`, `text` (1–2000), `createdAt: request.time` |

A user reply is **one batch**: create `messages/u{n}` and update the
parent's `userCount` to n and `lastUserAt`. The rules check each half
against the other (`getAfter` / `existsAfter`). So the count can't be
faked, and a reply can't be written without it.

### `blocked/{sender}`: senders who may not write

Admin only. Holds `createdAt` and an optional `note`.

## Who can do what (firestore.rules)

- **Anyone:**
  - **create** a well-formed message, unless its `sender` is blocked;
  - **get** one message by its id;
  - **read** its `messages`.

  There's no way to *list* messages, so knowing an id is the only way in.
  Only the phone that sent it has the id. There's no login, and no
  identifier beyond the random sender key.
- **The user (holder of the id):** reply, as above.
  - at most 20 replies per conversation;
  - at least 15 seconds apart, enforced by the server;
  - not if the sender is blocked;
  - they can't change status, team fields or the first message.
- **Admins** (Google sign-in, listed emails):
  - list and read everything;
  - set `status`, `seenAt`, `lastTeamAt`, `teamCount`, `done`, `resolution`;
  - write team messages, delete messages and conversations;
  - block a sender.

## Spam and abuse

| Scenario | Defence |
|---|---|
| Someone taps Send over and over | The app allows 3 new messages an hour and 8 a day, and refuses the same text twice in a day, with a friendly note. The Send button is disabled while sending. |
| Endless replies in one conversation | The server enforces at most 20 replies and 15 seconds between them. After 20, the app says to start a new message. |
| A script hammering Firestore with the public API key (no app) | **Firebase App Check** with Play Integrity: only the genuine app from Play can write. The app now attaches App Check tokens. You turn on enforcement in the console once the metrics show the real app's requests are verified (steps below). |
| A real user who keeps abusing it | **Block sender** in the panel. Their new messages and replies are refused, and the app tells them it couldn't send. Reinstalling makes a new key, but that's real effort, and App Check plus the limits still apply. |
| Offensive text | Delete the message or conversation in the panel. Text is always shown as plain text, never as HTML or links, in the app and in the panel. |
| Reading someone else's conversation | Impossible without its random 20-character id. Listing is denied. Ids never appear in analytics or logs. |
| Pretending to be the team | Only admins can write `from: 'team'` or change status. |
| Firestore bill from abuse | App Check, the limits above, and reads by id only. The background check reads one document per open conversation once a day. |

## Edge cases

| Case | Behaviour |
|---|---|
| Sent offline | The id exists at once. The message shows as **Sent** and syncs when back online, as before. |
| Messages sent before this update | The app never kept their ids, so they can't show in the app. The panel shows **Reply by email** / **Reply on WhatsApp** when a contact was left. |
| New phone, or restore | `feedback_threads` comes back with the backup. |
| Erase all data | Settings are kept, so conversations stay. |
| You delete a conversation | The app drops it from the list the next time it can't find it. |
| User replies to a conversation marked done | It stays done, but the panel shows it as **waiting for you** (the user wrote after your last reply), including under the Pending filter. |
| Notifications turned off | The red dot on More and on Your messages still shows. |
| You reply in a different language | Shown as written. |
| Your reply is long | Shown in full on the card. The notification shows the start. |
| Two admins | The rules list admin emails; add more there. |

## Being told about a reply

- **When the app opens or comes back:** it reads each open conversation (one document each). A new reply or status lights the dot on More, the More tab and the card. Opening Your messages clears it.
- **Once a day in the background (Android):** the same check. A new reply posts a notification, "The Kharcha team replied", with the start of the reply. Tapping it opens Your messages. Each reply notifies once.
- **Later, instant push:** a Cloud Function on new team messages sending FCM. This needs the Blaze (pay-as-you-go) plan; costs are near zero at this size.

Conversations stop being checked 60 days after their last activity, or 14
days after being marked done.

## App Check: turning it on

1. Firebase console → App Check → Apps → Android → **Play Integrity**.
   Paste the **App signing key** SHA-256 from Play Console → Setup → App
   integrity. Add the upload key's SHA-256 as well.
2. Ship this version and wait a few days. In App Check → APIs → Cloud
   Firestore, check that the "Verified requests" share is high. Requests
   from older versions show as unverified.
3. Press **Enforce** for Cloud Firestore. Older app versions then can't
   send feedback, import reports or load the apps list, so wait until most
   users have updated.
4. To use debug builds after that: run once, copy the debug token from the
   log, and add it under App Check → Manage debug tokens.

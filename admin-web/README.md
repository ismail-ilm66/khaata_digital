# Kharcha admin (admin-web)

The team's admin site: feedback and replies, import issues and the files
users sent, Insights from GA4, Our apps, Bank logos and Blocked senders.
It's a static site (Next.js `output: "export"`) on Firebase Hosting. It
talks to Firestore and the GA4 Data API from the browser, signed in with
Google, and has no server. Who's an admin is still set by
`firestore.rules`. DECISIONS #222 has the why. The old one-file admin,
`admin/index.html`, is kept as a rollback.

## Needs

Node 20.9 or newer (built with Node 24), and npm.

## Develop

```sh
cd admin-web
npm ci
npm run dev        # http://localhost:3000 — the real Firebase project; sign in as an admin
npm run demo       # the same app on made-up data: no sign-in, nothing read or written
```

`npm run demo` (or `npm run build:demo`) sets `NEXT_PUBLIC_ADMIN_DEMO=1`,
so the app runs on `src/lib/backend/demo.ts` instead of Firebase. A normal
build turns this off at build time, so the demo code and its data aren't
in the bundle. URL parameters show each state in demo mode:

| Parameter | Shows |
|---|---|
| `?state=loading` / `empty` / `error` | every list loading, empty or failed |
| `?auth=signedout` / `notadmin` | the sign-in and "not an admin" screens |
| `?ga=off` / `ended` / `disabled` / `dimension` | GA4 not connected, ended, the API off, a custom dimension not registered |
| `?theme=light` / `dark` | a fixed theme |

In demo mode a reply containing `#fail` is refused, to show the error and
the kept draft.

## Check

```sh
npm run lint
npm run typecheck
npm run build      # writes out/
npm run check      # all three
```

After a normal build, `grep -r demo_fb_ out/` should print nothing.

## Deploy

From the repository root:

```sh
firebase deploy --only hosting
```

`.firebaserc` sets the project (`kharcha-app-82fd3`). The hosting
`predeploy` in `firebase.json` runs `npm ci` and `npm run build` in
`admin-web/`, then uploads `admin-web/out`. A clean install every time is
slower, but what ships always matches `package-lock.json`.

**Rollback:** set `hosting.public` back to `admin`, remove `predeploy`, and
deploy again. That serves `admin/index.html` as before.

## Layout

- `src/app/*/page.tsx`: one route per page. Details use a query string,
  e.g. `/feedback/?id=…`, `/imports/?id=…`, because a static export has
  no dynamic routes.
- `src/lib/backend/`: the `AdminBackend` interface, with `firebase.ts`
  (the real one) and `demo.ts`. Every Firestore read and write is in
  `firebase.ts`, and the fields match `firestore.rules`.
- `src/lib/`: the pure logic. Feedback states, reply links, import
  facts, the GA4 requests and errors (`ga.ts`), and building the Insights
  view (`insights.ts`).
- `src/components/admin/`: the shell (sidebar, top bar, ⌘K), providers,
  confirm dialogs and the shared bits. `src/components/ui/` is shadcn/ui.
- `src/features/<page>/`: each page.

Shortcuts: ⌘K search; `/` focuses a list's search box; J/K move, Enter
opens, E marks done; in a conversation, R starts a reply, ⌘↵ sends and
Esc goes back.

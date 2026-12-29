// Invented sample data for demo mode (NEXT_PUBLIC_ADMIN_DEMO=1). Nothing
// here comes from Firestore or real users: example.com emails, made-up
// numbers, fake ids. Only bundled into a demo build.

import type { BlockedSender, Feedback, ImportFile, ImportIssue, Message, PromotedApp } from "@/lib/types"

const MIN = 60000
const H = 60 * MIN
const D = 24 * H

export function demoData(now = Date.now()) {
  const t = (ago: number) => now - ago

  const feedback: Feedback[] = [
    {
      id: "demo_fb_8Q2m", kind: "problem", sender: "demo_s_3fA9k2Lm", contact: "ayesha.k@example.com",
      text: "Backup to Google Drive says it's done, but when I restore on my new phone nothing shows. I have two years of entries in there.",
      appVersion: "1.1.2+26", system: "Android 14 · Pixel 7", language: "ur", country: "PK",
      createdAt: t(26 * H), seenAt: t(20 * H), status: "replied", lastTeamAt: t(20 * H), lastUserAt: t(2 * H), userCount: 1, teamCount: 1,
    },
    {
      id: "demo_fb_3kLp", kind: "idea", sender: "demo_s_Wq81", text: "Please add a way to split one bill between friends and see who has paid me back.",
      appVersion: "1.1.2+26", system: "iOS 18.2 · iPhone 13", language: "en", country: "AE", createdAt: t(5 * H),
    },
    {
      id: "demo_fb_Zt71", kind: "problem", sender: "demo_s_P0x2", contact: "0300 0000000",
      text: "The calculator gives 33.333333 when I divide 100 by 3. Can it round to 2 decimals like the amount field?",
      appVersion: "1.1.2+26", system: "Android 13 · Galaxy A54", language: "ur", country: "PK", createdAt: t(9 * H),
    },
    {
      id: "demo_fb_Hc90", kind: "other", sender: "demo_s_Lm55", contact: "bilal.r@example.com",
      text: "Is there a way to move my data to the iPhone version? I bought a new phone.",
      appVersion: "1.1.2+24", system: "Android 12 · Redmi Note 11", language: "en", country: "SA",
      createdAt: t(3 * D), seenAt: t(2 * D), status: "replied", lastTeamAt: t(2 * D), lastUserAt: t(26 * H), userCount: 1, teamCount: 1,
    },
    {
      id: "demo_fb_4nVe", kind: "idea", sender: "demo_s_Yy10", text: "Dark mode is lovely. Could the home screen widget follow it too?",
      appVersion: "1.1.2+25", system: "Android 14 · OnePlus 11", language: "en", country: "IN", createdAt: t(30 * H), seenAt: t(28 * H), status: "seen",
    },
    {
      id: "demo_fb_Q0aa", kind: "idea", sender: "demo_s_Rr42", contact: "sana.m@example.com",
      text: "A monthly budget per category with a warning at 80% would help a lot.",
      appVersion: "1.1.2+26", system: "iOS 17.6 · iPhone 12", language: "en", country: "GB", createdAt: t(2 * D),
    },
    {
      id: "demo_fb_old1", kind: "problem", contact: "+44 7700 900123",
      text: "The app closes when I open Reports on my old tablet.",
      appVersion: "1.0.10+17", system: "Android 9 · Galaxy Tab A", language: "en", country: "GB", createdAt: t(4 * D),
    },
    {
      id: "demo_fb_7Ruu", kind: "other", sender: "demo_s_Kk07", text: "Thank you for this app, it replaced my notebook completely.",
      appVersion: "1.1.2+24", system: "Android 11 · Vivo Y20", language: "ur", country: "PK",
      createdAt: t(3 * D + 4 * H), seenAt: t(3 * D), status: "replied", lastTeamAt: t(3 * D), teamCount: 1, done: true, resolution: "closed",
    },
    {
      id: "demo_fb_m2Xd", kind: "problem", sender: "demo_s_Zz99", contact: "imran.t@example.com",
      text: "Import from Hysab Kitab skipped all my transfers between cash and bank.",
      appVersion: "1.1.1+22", system: "Android 13 · Galaxy A14", language: "ur", country: "PK",
      createdAt: t(6 * D), seenAt: t(5 * D), status: "replied", lastTeamAt: t(6 * H), lastUserAt: t(5 * D), userCount: 1, teamCount: 2,
      done: true, resolution: "fixed",
    },
    {
      id: "demo_fb_spam", kind: "other", sender: "demo_s_blocked1", text: "Buy followers cheap at example dot com!!!",
      appVersion: "1.1.2+26", system: "Android 10 · Unknown", language: "en", country: "US", createdAt: t(8 * D), seenAt: t(8 * D), status: "seen",
      done: true, resolution: "closed",
    },
  ]

  const threads: Record<string, Message[]> = {
    demo_fb_8Q2m: [
      { id: "demo_m1", from: "team", createdAt: t(20 * H), text: "Sorry about that, Ayesha. Could you check that Settings → Backup shows the same Google account on both phones?" },
      { id: "u1", from: "user", createdAt: t(2 * H), text: "Yes, same account on both. It says the last backup was on 12 Dec." },
    ],
    demo_fb_Hc90: [
      { id: "demo_m2", from: "team", createdAt: t(2 * D), text: "Yes: make a backup on Android (More → Backup), then restore it on the iPhone with the same Google account." },
      { id: "u1", from: "user", createdAt: t(26 * H), text: "Do I need to sign in to Google Drive on the iPhone first?" },
    ],
    demo_fb_7Ruu: [{ id: "demo_m3", from: "team", createdAt: t(3 * D), text: "That's lovely to hear, thank you!" }],
    demo_fb_m2Xd: [
      { id: "demo_m4", from: "team", createdAt: t(5 * D + 2 * H), text: "Thanks for the report. Which version of Hysab Kitab made the file?" },
      { id: "u1", from: "user", createdAt: t(5 * D), text: "The latest one from the Play Store." },
      { id: "demo_m5", from: "team", createdAt: t(6 * H), text: "Fixed in 1.1.2+26: transfers between two of your accounts now import as transfers." },
    ],
  }

  const importIssues: ImportIssue[] = [
    {
      id: "demo_im_K21", problem: "failed", step: "read", format: "hysabKytab", extension: "xlsx", rows: 1204, records: 0, headerRow: 0,
      header: ["Date", "Account", "Category", "Amount", "Note"], sheets: ["ACTIVITIES", "CATEGORIES"],
      reason: "FormatException: Unexpected end of input (at offset 4096)", appVersion: "1.1.2+26", system: "Android 14 · Pixel 8",
      language: "en", country: "PK", createdAt: t(17 * H),
    },
    {
      id: "demo_im_P07", problem: "partial", step: "import", format: "mapped", extension: "csv", rows: 640, records: 612, headerRow: 2,
      unreadable: 28, header: ["Txn date", "Details", "Debit", "Credit", "Balance"], reason: "28 rows had no amount",
      appVersion: "1.1.2+24", system: "iOS 18.1 · iPhone 15", language: "en", country: "AE", createdAt: t(2 * D),
    },
    {
      id: "demo_im_B88", problem: "unreadable", step: "read", format: "", extension: "csv", rows: 88, records: 0, headerRow: -1,
      reason: "No column names found in the first 10 rows", appVersion: "1.1.1+22", system: "Android 12 · Redmi 10",
      language: "ur", country: "PK", createdAt: t(4 * D),
    },
    {
      id: "demo_im_C10", problem: "empty", step: "map", format: "hysabKytab", extension: "xlsx", rows: 312, records: 0, headerRow: 0,
      header: ["تاریخ", "رقم", "تفصیل"], sheets: ["Sheet1"], appVersion: "1.1.2+26", system: "Android 13 · Galaxy A34",
      language: "ur", country: "PK", createdAt: t(5 * D),
    },
    {
      id: "demo_im_D02", problem: "partial", step: "import", format: "hysabKytab", extension: "xlsx", rows: 980, records: 974, headerRow: 1,
      unpaired: 6, header: ["Date", "Account", "Category", "Amount", "Note", "#"], appVersion: "1.1.2+25", system: "Android 14 · Pixel 7a",
      language: "en", country: "PK", createdAt: t(9 * D), done: true,
    },
  ]

  const importFiles: ImportFile[] = [
    { id: "demo_file_1", name: "my-expenses-dec.xlsx", extension: "xlsx", size: 421_888, chunks: 1, issueId: "demo_im_K21", format: "hysabKytab", appVersion: "1.1.2+26", createdAt: t(17 * H) },
    { id: "demo_file_2", name: "statement (3).csv", extension: "csv", size: 18_420, chunks: 1, issueId: "demo_im_B88", format: "", appVersion: "1.1.1+22", createdAt: t(4 * D) },
    { id: "demo_file_3", name: "hisaab-2025.xlsx", extension: "xlsx", size: 2_301_220, chunks: 3, issueId: "demo_im_C10", format: "hysabKytab", appVersion: "1.1.2+26", createdAt: t(5 * D) },
    { id: "demo_file_4", name: "export-old.csv", extension: "csv", size: 52_004, chunks: 1, issueId: "demo_im_gone", format: "mapped", appVersion: "1.1.1+21", createdAt: t(12 * D) },
  ]

  const apps: PromotedApp[] = [
    {
      id: "demo_app_1", name: { en: "Namaz Times", ur: "نماز کے اوقات" }, tagline: { en: "Prayer times and qibla, offline", ur: "نماز کے اوقات اور قبلہ" },
      icon: "", android: "https://play.google.com/store/apps/details?id=com.example.namaz", ios: "", order: 1, visible: true,
    },
    {
      id: "demo_app_2", name: { en: "Bill Splitter" }, tagline: { en: "Share costs with friends" }, icon: "",
      android: "https://play.google.com/store/apps/details?id=com.example.split", ios: "https://apps.apple.com/app/id000000000", order: 2, visible: true,
    },
    { id: "demo_app_3", name: "Unit Converter", tagline: "Lengths, weights and more", icon: "", android: "", ios: "", order: 3, visible: false },
  ]

  const blocked: BlockedSender[] = [
    { id: "demo_s_blocked1", note: "Buy followers cheap at example dot com!!!", createdAt: t(8 * D) },
    { id: "demo_s_blocked2", note: "test test test test", createdAt: t(20 * D) },
  ]

  return { feedback, threads, importIssues, importFiles, apps, blocked, hiddenLogos: ["demobank"] }
}

/** A seeded random walk, the same on every load. */
function series(n: number, seed: number, start: number, rise: number, noise: number) {
  let s = seed
  const rnd = () => (s = (s * 16807) % 2147483647) / 2147483647
  return Array.from({ length: n }, (_, i) => Math.max(0, Math.round(start + rise * (i / n) ** 1.6 + rnd() * noise - (i % 7 === 3 ? noise / 2 : 0))))
}

interface Req {
  dateRanges?: { name?: string; startDate: string }[]
  dimensions?: { name: string }[]
  metrics?: { name: string }[]
}

const ymd = (d: Date) => `${d.getFullYear()}${String(d.getMonth() + 1).padStart(2, "0")}${String(d.getDate()).padStart(2, "0")}`

/** A made-up GA4 answer shaped like the Data API's. */
export function demoReport(req: Req, now = new Date()) {
  const dims = (req.dimensions || []).map((d) => d.name)
  const mets = (req.metrics || []).map((m) => m.name)
  const ranges = req.dateRanges || []
  const days = Math.max(1, parseInt(ranges[0]?.startDate || "30", 10) || 30)
  const twoRanges = ranges.length > 1
  const dimensionHeaders = [...dims, ...(twoRanges ? ["dateRange"] : [])].map((name) => ({ name }))
  const metricHeaders = mets.map((name) => ({ name, type: "TYPE_INTEGER" }))
  const row = (dv: string[], mv: (number | string)[]) => ({
    dimensionValues: dv.map((value) => ({ value })),
    metricValues: mv.map((v) => ({ value: String(v) })),
  })
  const cur = series(days, 11, 120, 190, 18)
  const prev = series(days, 29, 70, 60, 14)
  const inst = series(days, 7, 12, 28, 10)
  const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0)

  let rows: ReturnType<typeof row>[] = []
  if (!dims.length && mets.includes("crashFreeUsersRate")) {
    rows = [
      row(["cur"], [Math.round(sum(cur) / 4.1), sum(inst), 0.996, 5]),
      row(["prev"], [Math.round(sum(prev) / 3.8), Math.round(sum(inst) * 0.71), 0.994, 7]),
    ]
  } else if (dims[0] === "nthDay") {
    const yesterday = new Date(now)
    yesterday.setDate(yesterday.getDate() - 1)
    for (let i = 0; i < days; i++) {
      const d = new Date(yesterday)
      d.setDate(d.getDate() - (days - 1 - i))
      const p = new Date(d)
      p.setDate(p.getDate() - days)
      const nth = String(i).padStart(4, "0")
      rows.push(row([nth, ymd(d), "cur"], [cur[i], inst[i]]))
      rows.push(row([nth, ymd(p), "prev"], [prev[i], Math.round(inst[i] * 0.7)]))
    }
  } else if (dims[0] === "appVersion" && mets.length === 1) {
    rows = [
      row(["1.1.2+26"], [520]), row(["1.1.2+25"], [124]), row(["1.1.2+24"], [260]), row(["1.1.1+22"], [236]),
      row(["1.1.0+20"], [62]), row(["1.0.11+19"], [31]), row(["1.0.10+17"], [18]),
    ]
  } else if (dims[0] === "appVersion") {
    rows = [
      row(["1.1.2+26"], [520, 1, 0.998]), row(["1.1.2+24"], [300, 2, 0.993]), row(["1.1.1+22"], [260, 2, 0.992]),
      row(["1.1.0+20"], [90, 0, 1]), row(["1.0.11+19"], [40, 0, 1]),
    ]
  } else if (dims[0] === "dateHour") {
    const d = new Date(now)
    d.setHours(Math.max(0, d.getHours() - 2))
    rows = [row([`${ymd(d)}${String(d.getHours()).padStart(2, "0")}`], [812])]
  } else if (dims[0] === "customEvent:via") {
    rows = [row(["(not set)"], [2847]), row(["duplicate"], [593]), row(["add_again"], [356]), row(["reminder"], [158])]
  } else if (dims[0] === "customEvent:format") {
    rows = [row(["hysabKytab"], [86]), row(["mapped"], [33])]
  } else if (dims[0] === "unifiedScreenName") {
    rows = [row(["sheet/calculator"], [37])]
  }
  return { dimensionHeaders, metricHeaders, rows, rowCount: rows.length }
}

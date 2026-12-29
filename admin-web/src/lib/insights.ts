// What Insights shows, from GA4's reports and the Firestore lists: the
// same sums as admin/index.html's renderInsights, as data for React.

import { isPendingFeedback, isWaiting } from "@/lib/feedback"
import { DAY, dayLabelShort, fmt, newerFirst, plural, share } from "@/lib/format"
import { gaDate, gaRows, type GaError, type GaResult } from "@/lib/ga"
import type { Feedback, ImportIssue } from "@/lib/types"

export type Range = 7 | 30 | 90
export const RANGES: Range[] = [7, 30, 90]

export interface GaCache {
  at: number
  std: GaResult[]
  custom: GaResult[]
}

export type Panel<T> =
  | { state: "off" }
  | { state: "unavailable" }
  | { state: "loading" }
  | { state: "error"; error: GaError }
  | { state: "ok"; value: T }

export interface Bar {
  label: string
  /** 0…1 */
  fill: number
  value: string
  grey?: boolean
  title: string
}

export interface Change {
  text: string
  dir: "up" | "down" | "none"
  title: string
}

export interface InsightsInput {
  days: Range
  connected: boolean
  loading: boolean
  error: GaError | null
  cache: GaCache | undefined
  feedback: Feedback[]
  importIssues: ImportIssue[]
  now?: number
}

const fmtName: Record<string, string> = { hysabKytab: "Hysab Kitab", mapped: "Other CSV", unknown: "Not recognised" }
const viaName: Record<string, string> = { reminder: "From a reminder", duplicate: "Duplicate", add_again: "Add again" }

export function change(cur: number | undefined, prev: number | undefined, days: number): Change {
  const vs = `vs previous ${days} days`
  if (!prev) return { text: cur ? "nothing before" : "–", dir: "none", title: vs }
  const p = Math.round((((cur || 0) - prev) / prev) * 100)
  if (!p) return { text: "steady", dir: "none", title: `${fmt(prev)} ${vs}` }
  return { text: `${Math.abs(p)}%`, dir: p > 0 ? "up" : "down", title: `${fmt(prev)} ${vs}` }
}

export function buildInsights(input: InsightsInput) {
  const { days, connected, loading, error, cache, feedback, importIssues } = input
  const now = input.now ?? Date.now()
  const off = !connected || !!error
  const std = cache?.std || []
  const custom = cache?.custom || []

  /** A GA4 report, or why there isn't one. */
  function part<T>(rep: GaResult | undefined, draw: (rep: GaResult) => T): Panel<T> {
    if (!connected) return { state: "off" }
    if (error) return { state: "unavailable" }
    if (!rep) return { state: "loading" }
    if (rep.error) return { state: "error", error: rep.error }
    return { state: "ok", value: draw(rep) }
  }

  // Firestore: the same whole days as GA4.
  const today0 = new Date(now).setHours(0, 0, 0, 0)
  const from = today0 - days * DAY
  const prevFrom = today0 - 2 * days * DAY
  const t = (m: { createdAt: number | null }) => m.createdAt ?? 0
  const inCur = (m: { createdAt: number | null }) => t(m) >= from && t(m) < today0
  const inPrev = (m: { createdAt: number | null }) => t(m) >= prevFrom && t(m) < from

  // How fresh GA4 is.
  let fresh = "GA4 not connected"
  if (connected && loading) fresh = "Loading GA4…"
  else if (connected && std[4] && !std[4].error) {
    const h = gaRows(std[4])[0]?.d.dateHour
    fresh = h
      ? `GA4 data up to ${h.slice(8, 10)}:00 ${gaDate(h).getTime() === today0 ? "today" : dayLabelShort(gaDate(h))}`
      : "GA4: nothing yet"
  } else if (connected && error) fresh = "GA4 unavailable"

  // Headline numbers.
  const k = Object.fromEntries(gaRows(std[0]).map((r) => [r.d.dateRange, r.m]))
  const kc = k.cur || {}
  const kp = k.prev || {}
  // No Crashlytics data in GA4 reads as a rate of 0 with no one affected.
  const hasCrash = (r?: Record<string, number>) => !!r && (r.crashFreeUsersRate > 0 || r.crashAffectedUsers > 0)
  const kpiState: "ok" | "off" | "error" | "loading" = off ? "off" : !std[0] ? "loading" : std[0].error ? "error" : "ok"
  let crash: { rate: number; affected: number; pts: number | null } | null = null
  if (hasCrash(kc)) {
    crash = {
      rate: kc.crashFreeUsersRate,
      affected: kc.crashAffectedUsers,
      pts: hasCrash(kp) ? (kc.crashFreeUsersRate - kp.crashFreeUsersRate) * 100 : null,
    }
  }

  // Open: not done, or waiting for a reply; the Feedback page's count.
  const open = feedback.filter(isPendingFeedback).length
  const waiting = feedback.filter(isWaiting).length
  const newFb = feedback.filter(inCur).length
  const newFbBefore = feedback.filter(inPrev).length

  const kpis = {
    state: kpiState,
    active: { value: kc.activeUsers || 0, change: change(kc.activeUsers, kp.activeUsers, days) },
    installs: { value: kc.newUsers || 0, change: change(kc.newUsers, kp.newUsers, days) },
    crash,
    feedback: {
      open,
      waiting,
      total: feedback.length,
      newCur: newFb,
      newPrev: newFbBefore,
      title: `${fmt(newFb)} new in the last ${days} days, ${fmt(newFbBefore)} the ${days} days before · ${fmt(feedback.length)} in all`,
    },
  }

  // Daily active users: this period, and the one before dashed.
  const dau = part(std[1], (rep) => {
    const cur = Array<number>(days).fill(0)
    const prev = Array<number>(days).fill(0)
    const installs = Array<number>(days).fill(0)
    let base: number | null = null
    for (const r of gaRows(rep)) {
      const i = Number(r.d.nthDay)
      if (!(i >= 0 && i < days)) continue
      if (r.d.dateRange === "prev") prev[i] = r.m.activeUsers
      else {
        cur[i] = r.m.activeUsers
        installs[i] = r.m.newUsers || 0
        if (base === null && r.d.date) base = gaDate(r.d.date).getTime() - i * DAY
      }
    }
    const b = base ?? from
    // Dates by calendar day, not 24 h steps, so a clock change can't shift them.
    const at = (tt: number, n: number) => {
      const d = new Date(tt)
      d.setDate(d.getDate() + n)
      return d
    }
    return {
      cur,
      prev,
      installs,
      dates: cur.map((_, i) => at(b, i)),
      prevDates: cur.map((_, i) => at(b, i - days)),
    }
  })

  // Versions in use (last 7 days, whatever the range: "in use" means now).
  const versions = part(std[2], (rep) => {
    const list = gaRows(rep)
      .filter((r) => r.m.activeUsers > 0)
      .sort((a, b) => newerFirst(a.d.appVersion, b.d.appVersion))
    if (!list.length) return null
    const total = list.reduce((s, r) => s + r.m.activeUsers, 0)
    const latest = list[0].d.appVersion.split("+")[0]
    const shown: { label: string; n: number; grey: boolean; title?: string }[] = list
      .slice(0, 4)
      .map((r) => ({ label: r.d.appVersion, n: r.m.activeUsers, grey: r.d.appVersion.split("+")[0] !== latest }))
    const rest = list.slice(4)
    if (rest.length) {
      shown.push({
        label: rest.length === 1 ? rest[0].d.appVersion : `Older (${rest.length})`,
        n: rest.reduce((s, r) => s + r.m.activeUsers, 0),
        grey: true,
        title: rest.map((r) => `${r.d.appVersion}: ${fmt(r.m.activeUsers)}`).join(", "),
      })
    }
    const bars: Bar[] = shown.map((v) => ({
      label: v.label,
      fill: v.n / total,
      value: share(v.n / total),
      grey: v.grey,
      title: v.title || `${v.label}: ${fmt(v.n)} active users`,
    }))
    return { bars, latest }
  })

  // How entries are added: entry_added by its via parameter.
  const calc = custom[2] && !custom[2].error ? gaRows(custom[2]).reduce((s, r) => s + r.m.screenPageViews, 0) : null
  const entries = part(custom[0], (rep) => {
    const by: Record<string, number> = {}
    for (const r of gaRows(rep)) {
      const way = viaName[r.d["customEvent:via"]] || "Add screen"
      by[way] = (by[way] || 0) + r.m.eventCount
    }
    const total = Object.values(by).reduce((s, n) => s + n, 0)
    const bars: Bar[] = Object.entries(by)
      .sort((a, b) => b[1] - a[1])
      .map(([label, n]) => ({ label, fill: n / total, value: share(n / total), title: `${label}: ${fmt(n)} entries` }))
    return { total, bars, calc }
  })

  // Imports: finished (GA4 import events) against problems reported (Firestore).
  const key = (f?: string) => (!f || f === "(not set)" ? "unknown" : f)
  const issues = importIssues.filter(inCur)
  const problems: Record<string, number> = {}
  for (const m of issues) problems[key(m.format)] = (problems[key(m.format)] || 0) + 1
  const byVersion: Record<string, number> = {}
  for (const m of issues) byVersion[m.appVersion || "?"] = (byVersion[m.appVersion || "?"] || 0) + 1
  const max = Math.max(1, ...Object.values(problems), ...Object.values(byVersion))
  const listOf = (o: Record<string, number>, name: (k: string) => string): Bar[] =>
    Object.entries(o)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([kk, n]) => ({
        label: name(kk),
        fill: n / max,
        value: fmt(n),
        grey: kk === "unknown",
        title: `${name(kk)}: ${plural(n, "problem reported", "problems reported")}`,
      }))
  const problemBars = {
    count: issues.length,
    byFormat: listOf(problems, (kk) => fmtName[kk] || kk),
    byVersion: listOf(byVersion, (kk) => kk).sort((a, b) => newerFirst(a.label, b.label)),
  }
  let imports: {
    sub: string
    mode: "ga" | "problems"
    note?: { kind: "error"; error: GaError } | { kind: "loading" }
    ga?: { bars: Bar[]; ok: number; bad: number }
    problems: typeof problemBars
  }
  if (off || !custom[1] || custom[1].error) {
    imports = {
      sub: `Problems reported in the app, last ${days} days`,
      mode: "problems",
      note: !off && custom[1]?.error ? { kind: "error", error: custom[1].error } : off ? undefined : { kind: "loading" },
      problems: problemBars,
    }
  } else {
    const done: Record<string, number> = {}
    for (const r of gaRows(custom[1])) {
      const f = key(r.d["customEvent:format"])
      done[f] = (done[f] || 0) + r.m.eventCount
    }
    const formats = [...new Set([...Object.keys(done), ...Object.keys(problems)])]
      .map((f) => ({ f, ok: done[f] || 0, bad: problems[f] || 0 }))
      .sort((a, b) => b.ok + b.bad - (a.ok + a.bad))
    const ok = formats.reduce((s, x) => s + x.ok, 0)
    const bad = formats.reduce((s, x) => s + x.bad, 0)
    imports = {
      sub: `Imported (GA4) vs problems reported, by format, last ${days} days`,
      mode: "ga",
      ga: {
        ok,
        bad,
        bars: formats.map((x) => ({
          label: fmtName[x.f] || x.f,
          fill: x.ok / (x.ok + x.bad),
          value: share(x.ok / (x.ok + x.bad)),
          grey: x.f === "unknown",
          title: `${fmtName[x.f] || x.f}: ${fmt(x.ok)} imported, ${plural(x.bad, "problem reported", "problems reported")}`,
        })),
      },
      problems: problemBars,
    }
  }

  // Crashes: GA4 has users, not issues; the issues are in Crashlytics.
  const crashes = part(std[3], (rep) =>
    gaRows(rep)
      .filter((r) => r.m.activeUsers > 0 && hasCrash(r.m))
      .sort((a, b) => b.m.crashAffectedUsers - a.m.crashAffectedUsers || newerFirst(a.d.appVersion, b.d.appVersion))
      .slice(0, 5)
      .map((r) => ({
        version: r.d.appVersion,
        users: r.m.activeUsers,
        crashed: r.m.crashAffectedUsers,
        rate: r.m.crashFreeUsersRate,
      })),
  )

  return { days, off, fresh, kpis, dau, versions, entries, imports, crashes }
}

export type InsightsView = ReturnType<typeof buildInsights>

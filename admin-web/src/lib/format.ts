import type { Millis } from "@/lib/types"

export const DAY = 864e5

export const fmt = (n: number | undefined | null) => Number(n || 0).toLocaleString()

export const plural = (n: number, one: string, many: string) => `${fmt(n)} ${n === 1 ? one : many}`

/** "2 h ago"; a time still on its way is "just now". */
export function ago(ts: Millis, now = Date.now()) {
  if (!ts) return "just now"
  const mins = Math.round((now - ts) / 60000)
  return mins < 1
    ? "just now"
    : mins < 60
      ? `${mins} min ago`
      : mins < 1440
        ? `${Math.round(mins / 60)} h ago`
        : `${Math.round(mins / 1440)} d ago`
}

/** "28 Dec, 07:19" */
export function dateTime(ts: Millis) {
  if (!ts) return "Just now"
  return new Date(ts).toLocaleString(undefined, { day: "numeric", month: "short", hour: "numeric", minute: "2-digit" })
}

/** Today's admin's when(): "28 Dec, 07:19 · 2 h ago". */
export const when = (ts: Millis) => (ts ? `${dateTime(ts)} · ${ago(ts)}` : "Just now")

export const timeOnly = (ts: Millis) =>
  ts ? new Date(ts).toLocaleTimeString(undefined, { hour: "2-digit", minute: "2-digit" }) : "now"

export function dayHeading(ts: Millis, now = new Date()) {
  const d = ts ? new Date(ts) : now
  const today = new Date(now).setHours(0, 0, 0, 0)
  const that = new Date(d).setHours(0, 0, 0, 0)
  if (that === today) return "Today"
  if (that === today - DAY) return "Yesterday"
  return d.toLocaleDateString(undefined, { weekday: "long", day: "numeric", month: "long" })
}

export const kb = (n: number) => (n >= 1048576 ? `${(n / 1048576).toFixed(1)} MB` : `${Math.max(1, Math.round(n / 1024))} KB`)

export const share = (x: number) => (x > 0 && x < 0.005 ? "<1%" : `${Math.round(x * 100)}%`)

export const compact = (n: number) =>
  n >= 1e6 ? `${+(n / 1e6).toFixed(1)}M` : n >= 1e4 ? `${Math.round(n / 1e3)}k` : n >= 1e3 ? `${+(n / 1e3).toFixed(1)}k` : String(n)

const vparts = (v: string) => String(v).split(/[.+]/).map((p) => (/^\d+$/.test(p) ? Number(p) : -1))

/** App versions, newest first: 1.1.2+26 before 1.1.2+25 before 1.1.1+22. */
export function newerFirst(a: string, b: string) {
  const x = vparts(a)
  const y = vparts(b)
  for (let i = 0; i < Math.max(x.length, y.length); i++) {
    if ((y[i] ?? -1) !== (x[i] ?? -1)) return (y[i] ?? -1) - (x[i] ?? -1)
  }
  return 0
}

const regions = typeof Intl !== "undefined" && "DisplayNames" in Intl ? new Intl.DisplayNames(["en"], { type: "region" }) : null
const languages =
  typeof Intl !== "undefined" && "DisplayNames" in Intl ? new Intl.DisplayNames(["en"], { type: "language" }) : null

export function countryName(code?: string) {
  if (!code) return ""
  try {
    return regions?.of(code.toUpperCase()) || code
  } catch {
    return code
  }
}

export function languageName(code?: string) {
  if (!code) return ""
  try {
    return languages?.of(code) || code
  } catch {
    return code
  }
}

export function greeting(now = new Date()) {
  const h = now.getHours()
  return h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
}

/** "28 Dec" */
export const dayLabelShort = (d: Date) => d.toLocaleDateString(undefined, { day: "numeric", month: "short" })

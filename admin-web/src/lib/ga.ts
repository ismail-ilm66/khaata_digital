// GA4 Data API from the browser (DECISIONS #220), as admin/index.html did.

import type { GaToken } from "@/lib/backend/types"

const GA_KEY = "kharcha.ga4"

// ── Token: sessionStorage only (never localStorage), per email ──

export function gaStored(): GaToken | null {
  if (typeof window === "undefined") return null
  try {
    return JSON.parse(sessionStorage.getItem(GA_KEY) || "null") as GaToken | null
  } catch {
    return null
  }
}

export function gaStore(t: GaToken) {
  sessionStorage.setItem(GA_KEY, JSON.stringify(t))
}

export function gaForget() {
  if (typeof window !== "undefined") sessionStorage.removeItem(GA_KEY)
}

/** Google ended it early: keep who it was for, so the card says Reconnect. */
export function gaExpire() {
  const t = gaStored()
  if (t) gaStore({ ...t, exp: 0 })
}

/** The token for this account, if it has more than a minute left. */
export function gaToken(email: string | undefined, now = Date.now()) {
  const t = gaStored()
  return t && email && t.email === email && t.exp > now + 60000 ? t.token : null
}

// ── Errors ──

export type GaErrorKind = "expired" | "disabled" | "scope" | "denied" | "quota" | "dimension" | "other"

export interface GaError {
  kind: GaErrorKind
  message: string
  /** The custom dimension GA4 doesn't know, for "dimension". */
  param?: string
  activation?: string
}

interface GaErrorBody {
  message?: string
  details?: { reason?: string; metadata?: { activationUrl?: string } }[]
}

export function gaError(status: number, e: GaErrorBody = {}): GaError {
  const details = e.details || []
  const reasons = details.map((d) => d.reason).filter(Boolean)
  const message = e.message || `Google Analytics answered ${status}.`
  const param = /customEvent:(\w+)/.exec(message)?.[1]
  const kind: GaErrorKind =
    status === 401
      ? "expired"
      : reasons.includes("SERVICE_DISABLED") || /has not been used|is disabled/i.test(message)
        ? "disabled"
        : reasons.includes("ACCESS_TOKEN_SCOPE_INSUFFICIENT")
          ? "scope"
          : status === 403
            ? "denied"
            : status === 429
              ? "quota"
              : status === 400 && param
                ? "dimension"
                : "other"
  return { kind, message, param, activation: details.find((d) => d.metadata?.activationUrl)?.metadata?.activationUrl }
}

/** Kinds that stop every panel, not just one. */
export const ACCOUNT_WIDE: GaErrorKind[] = ["expired", "disabled", "denied", "scope", "quota"]

export const isGaError = (e: unknown): e is GaError =>
  !!e && typeof e === "object" && "kind" in e && "message" in e

// ── Reports ──

export interface GaReport {
  dimensionHeaders?: { name: string }[]
  metricHeaders?: { name: string }[]
  rows?: { dimensionValues: { value: string }[]; metricValues: { value: string }[] }[]
}

/** A report, or why this one failed (the others may be fine). */
export type GaResult = GaReport & { error?: GaError }

export type GaFetch = (method: string, body: unknown, token: string) => Promise<Response>

async function ga(fetcher: GaFetch, token: string, method: string, body: unknown) {
  let r: Response
  try {
    r = await fetcher(method, body, token)
  } catch (e) {
    throw { kind: "other", message: `Couldn't reach Google Analytics (${(e as Error).message}).` } satisfies GaError
  }
  const json = await r.json().catch(() => ({}))
  if (!r.ok) throw gaError(r.status, (json as { error?: GaErrorBody }).error)
  return json as { reports?: GaReport[] } & GaReport
}

/** One batchRunReports; if it fails on one report, ask report by report. */
export async function gaBatch(fetcher: GaFetch, token: string, requests: unknown[]): Promise<GaResult[]> {
  try {
    const json = await ga(fetcher, token, "batchRunReports", { requests })
    return requests.map((_, i) => json.reports?.[i] || {})
  } catch (e) {
    if (isGaError(e) && ACCOUNT_WIDE.includes(e.kind)) throw e
    return Promise.all(
      requests.map((r) =>
        ga(fetcher, token, "runReport", r).catch((error: unknown) => {
          if (isGaError(error) && ACCOUNT_WIDE.includes(error.kind)) throw error
          return { error: isGaError(error) ? error : { kind: "other" as const, message: String(error) } }
        }),
      ),
    )
  }
}

/**
 * Whole days ending yesterday, against the same number of days before.
 * std: [kpis, daily users, versions (7 days), crashes by version, freshness].
 * custom: [entries by via, imports by format, calculator opens].
 */
export function reportRequests(days: number) {
  const cur = { name: "cur", startDate: `${days}daysAgo`, endDate: "yesterday" }
  const prev = { name: "prev", startDate: `${days * 2}daysAgo`, endDate: `${days + 1}daysAgo` }
  const m = (...names: string[]) => names.map((name) => ({ name }))
  const exact = (fieldName: string, value: string) => ({ filter: { fieldName, stringFilter: { value, matchType: "EXACT" } } })
  return {
    std: [
      { dateRanges: [cur, prev], metrics: m("activeUsers", "newUsers", "crashFreeUsersRate", "crashAffectedUsers") },
      // newUsers rides along for the installs sparkline: no extra report.
      { dateRanges: [cur, prev], dimensions: m("nthDay", "date"), metrics: m("activeUsers", "newUsers"), limit: 1000 },
      { dateRanges: [{ startDate: "7daysAgo", endDate: "yesterday" }], dimensions: m("appVersion"), metrics: m("activeUsers"), limit: 100 },
      { dateRanges: [cur], dimensions: m("appVersion"), metrics: m("activeUsers", "crashAffectedUsers", "crashFreeUsersRate"), limit: 100 },
      {
        dateRanges: [{ startDate: "yesterday", endDate: "today" }],
        dimensions: m("dateHour"),
        metrics: m("eventCount"),
        orderBys: [{ dimension: { dimensionName: "dateHour" }, desc: true }],
        limit: 1,
      },
    ],
    custom: [
      { dateRanges: [cur], dimensions: m("customEvent:via"), metrics: m("eventCount"), dimensionFilter: exact("eventName", "entry_added") },
      { dateRanges: [cur], dimensions: m("customEvent:format"), metrics: m("eventCount"), dimensionFilter: exact("eventName", "import") },
      {
        dateRanges: [cur],
        dimensions: m("unifiedScreenName"),
        metrics: m("screenPageViews"),
        dimensionFilter: exact("unifiedScreenName", "sheet/calculator"),
      },
    ],
  }
}

/** A row as dimension values (d) and metric values (m), by name. */
export interface GaRow {
  d: Record<string, string>
  m: Record<string, number>
}

export function gaRows(rep: GaReport | undefined): GaRow[] {
  const dims = (rep?.dimensionHeaders || []).map((h) => h.name)
  const mets = (rep?.metricHeaders || []).map((h) => h.name)
  return (rep?.rows || []).map((r) => {
    const row: GaRow = { d: {}, m: {} }
    dims.forEach((name, i) => {
      row.d[name] = r.dimensionValues[i]?.value ?? ""
    })
    mets.forEach((name, i) => {
      row.m[name] = Number(r.metricValues[i]?.value) || 0
    })
    return row
  })
}

export const gaDate = (s: string) => new Date(+s.slice(0, 4), +s.slice(4, 6) - 1, +s.slice(6, 8))

"use client"

import * as React from "react"

import { useAdmin } from "@/components/admin/admin-provider"
import { gaBatch, gaExpire, gaStore, gaStored, gaToken, isGaError, reportRequests, type GaError } from "@/lib/ga"
import { buildInsights, type GaCache, type InsightsView, type Range } from "@/lib/insights"

const CACHE_MS = 15 * 60000

interface InsightsContextValue {
  days: Range
  setDays(d: Range): void
  connected: boolean
  /** A connection for this account ran out (Reconnect, not Connect). */
  ended: boolean
  /** Minutes the GA4 token has left, when connected. */
  minutesLeft: number | null
  loading: boolean
  error: GaError | null
  connecting: boolean
  note: string
  connect(): Promise<void>
  refresh(): void
  /** Load this range if it isn't cached (or is older than 15 minutes). */
  ensure(): void
  view: InsightsView
}

const InsightsContext = React.createContext<InsightsContextValue | null>(null)

export function useInsights() {
  const ctx = React.useContext(InsightsContext)
  if (!ctx) throw new Error("useInsights must be used inside InsightsProvider")
  return ctx
}

/** For pages that show GA4: loads the range when needed. */
export function useInsightsAutoload() {
  const ins = useInsights()
  const { ensure } = ins
  React.useEffect(() => {
    ensure()
  }, [ensure])
  return ins
}

export function InsightsProvider({ children }: { children: React.ReactNode }) {
  const { backend, auth, feedback, importIssues } = useAdmin()
  const email = auth.user?.email
  const [days, setDaysState] = React.useState<Range>(30)
  const [cache, setCache] = React.useState<{ email?: string; byDays: Partial<Record<Range, GaCache>> }>({ byDays: {} })
  const [loading, setLoading] = React.useState(false)
  const [error, setError] = React.useState<GaError | null>(null)
  const [connecting, setConnecting] = React.useState(false)
  const [note, setNote] = React.useState("")
  // sessionStorage isn't reactive: bump on connect / expire; tick for "min left".
  const [tokenVersion, setTokenVersion] = React.useState(0)
  const [now, setNow] = React.useState(() => Date.now())
  const inFlight = React.useRef<Range | null>(null)

  React.useEffect(() => {
    const t = setInterval(() => setNow(Date.now()), 30000)
    return () => clearInterval(t)
  }, [])

  // Another account: nothing cached is theirs.
  const byDays = React.useMemo(() => (cache.email === email ? cache.byDays : {}), [cache, email])
  // eslint-disable-next-line react-hooks/exhaustive-deps
  const token = React.useMemo(() => gaToken(email, now), [email, now, tokenVersion])
  const connected = !!token
  const stored = React.useMemo(() => gaStored(), [tokenVersion, email]) // eslint-disable-line react-hooks/exhaustive-deps
  const ended = !connected && !!email && stored?.email === email
  const minutesLeft = connected && stored ? Math.max(0, Math.round((stored.exp - now) / 60000)) : null

  const load = React.useCallback(
    async (d: Range) => {
      if (!backend || !token || inFlight.current === d) return
      inFlight.current = d
      setLoading(true)
      setError(null)
      try {
        const q = reportRequests(d)
        const fetcher = backend.analyticsFetch.bind(backend)
        const [std, custom] = await Promise.all([gaBatch(fetcher, token, q.std), gaBatch(fetcher, token, q.custom)])
        setCache((c) => ({ email, byDays: { ...(c.email === email ? c.byDays : {}), [d]: { at: Date.now(), std, custom } } }))
      } catch (e) {
        const err: GaError = isGaError(e) ? e : { kind: "other", message: String(e) }
        if (err.kind === "expired") {
          // Google ended it early: keep who it was for, so the card says Reconnect.
          gaExpire()
          setTokenVersion((v) => v + 1)
        } else setError(err)
      } finally {
        inFlight.current = null
        setLoading(false)
      }
    },
    [backend, token, email],
  )

  const ensure = React.useCallback(() => {
    const c = byDays[days]
    if (connected && !loading && !error && (!c || Date.now() - c.at > CACHE_MS)) void load(days)
  }, [byDays, days, connected, loading, error, load])

  const setDays = React.useCallback((d: Range) => {
    setDaysState(d)
    setError(null)
  }, [])

  const refresh = React.useCallback(() => {
    setCache((c) => {
      const next = { ...c.byDays }
      delete next[days]
      return { ...c, byDays: next }
    })
    setError(null)
  }, [days])

  const connect = React.useCallback(async () => {
    if (!backend || !email || connecting) return
    setConnecting(true)
    setNote("")
    try {
      const t = await backend.connectAnalytics()
      gaStore(t)
      setCache({ email, byDays: {} })
      setError(null)
      setNow(Date.now())
      setTokenVersion((v) => v + 1)
    } catch (e) {
      const code = (e as { code?: string }).code
      setNote(
        code === "auth/user-mismatch"
          ? `Pick ${email}, the account signed in here. To use another account, sign out and sign in with it.`
          : code === "auth/popup-blocked"
            ? "The browser blocked the Google window. Allow pop-ups for this page and try again."
            : code === "auth/popup-closed-by-user" || code === "auth/cancelled-popup-request"
              ? ""
              : `Couldn't connect: ${code || (e as Error).message}`,
      )
    } finally {
      setConnecting(false)
    }
  }, [backend, email, connecting])

  const view = React.useMemo(
    () =>
      buildInsights({
        days,
        connected,
        loading,
        error,
        cache: byDays[days],
        feedback: feedback.data,
        importIssues: importIssues.data,
      }),
    [days, connected, loading, error, byDays, feedback.data, importIssues.data],
  )

  const value = React.useMemo<InsightsContextValue>(
    () => ({ days, setDays, connected, ended, minutesLeft, loading, error, connecting, note, connect, refresh, ensure, view }),
    [days, setDays, connected, ended, minutesLeft, loading, error, connecting, note, connect, refresh, ensure, view],
  )
  return <InsightsContext.Provider value={value}>{children}</InsightsContext.Provider>
}

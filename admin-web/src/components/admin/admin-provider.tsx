"use client"

import * as React from "react"

import { loadBackend } from "@/lib/backend"
import type { AdminBackend, OnData, OnError, Unsubscribe } from "@/lib/backend/types"
import { gaForget, gaStored } from "@/lib/ga"
import type {
  AdminError,
  AdminUser,
  BlockedSender,
  Feedback,
  ImportFile,
  ImportIssue,
  PromotedApp,
} from "@/lib/types"

export interface Live<T> {
  status: "loading" | "ready" | "error"
  data: T
  error?: AdminError
}

export type ListKey = "feedback" | "importIssues" | "importFiles" | "apps" | "blocked" | "hiddenLogos"

type Lists = {
  feedback: Live<Feedback[]>
  importIssues: Live<ImportIssue[]>
  importFiles: Live<ImportFile[]>
  apps: Live<PromotedApp[]>
  blocked: Live<BlockedSender[]>
  hiddenLogos: Live<string[]>
}

type AuthState =
  | { status: "loading"; user: null }
  | { status: "signedOut"; user: null }
  | { status: "signedIn"; user: AdminUser }

interface AdminContextValue extends Lists {
  backend: AdminBackend | null
  auth: AuthState
  /** Firestore refused this account: it isn't in firestore.rules. */
  notAdmin: boolean
  signInError: string
  signingIn: boolean
  signIn(): Promise<void>
  signOut(): Promise<void>
  /** Sign out, then straight into Google's account picker. */
  switchAccount(): Promise<void>
  /** Listen again after an error. */
  retry(key: ListKey): void
}

const AdminContext = React.createContext<AdminContextValue | null>(null)

export function useAdmin() {
  const ctx = React.useContext(AdminContext)
  if (!ctx) throw new Error("useAdmin must be used inside AdminProvider")
  return ctx
}

/** The backend, once loaded; components below the gate can rely on it. */
export function useBackend(): AdminBackend {
  const { backend } = useAdmin()
  if (!backend) throw new Error("Backend not ready")
  return backend
}

const LOADING: Live<never[]> = { status: "loading", data: [] }

type Watchers = { [K in ListKey]: (b: AdminBackend, d: OnData<Lists[K]["data"]>, e: OnError) => Unsubscribe }
const WATCH: Watchers = {
  feedback: (b, d, e) => b.watchFeedback(d, e),
  importIssues: (b, d, e) => b.watchImportIssues(d, e),
  importFiles: (b, d, e) => b.watchImportFiles(d, e),
  apps: (b, d, e) => b.watchApps(d, e),
  blocked: (b, d, e) => b.watchBlocked(d, e),
  hiddenLogos: (b, d, e) => b.watchHiddenLogos(d, e),
}

// Lists anyone may read: a refusal there doesn't mean "not an admin".
const PUBLIC: ListKey[] = ["apps", "hiddenLogos"]

/**
 * One live list while signed in. `session` changes on sign-in, sign-out and
 * retry; until the new listener answers, the list reads as loading. The
 * cleanup makes StrictMode's mount, unmount, mount leave one listener.
 */
function useLive<K extends ListKey>(
  key: K,
  backend: AdminBackend | null,
  session: string | null,
  onDenied: () => void,
): Lists[K] {
  type T = Lists[K]["data"]
  const [state, setState] = React.useState<{ session: string | null; live: Live<T> } | null>(null)
  const denied = React.useRef(onDenied)
  React.useEffect(() => {
    denied.current = onDenied
  })
  React.useEffect(() => {
    if (!backend || !session) return
    return WATCH[key](
      backend,
      (data) => setState({ session, live: { status: "ready", data } }),
      (error) => {
        if (error.code === "permission-denied" && !PUBLIC.includes(key)) denied.current()
        setState((s) => ({ session, live: { status: "error", error, data: (s?.session === session ? s.live.data : []) as T } }))
      },
    )
  }, [key, backend, session])
  return (state && state.session === session ? state.live : LOADING) as Lists[K]
}

export function AdminProvider({ children }: { children: React.ReactNode }) {
  const [backend, setBackend] = React.useState<AdminBackend | null>(null)
  const [auth, setAuth] = React.useState<AuthState>({ status: "loading", user: null })
  const [notAdmin, setNotAdmin] = React.useState(false)
  const [signInError, setSignInError] = React.useState("")
  const [signingIn, setSigningIn] = React.useState(false)
  const [retries, setRetries] = React.useState<Record<ListKey, number>>({
    feedback: 0, importIssues: 0, importFiles: 0, apps: 0, blocked: 0, hiddenLogos: 0,
  })

  React.useEffect(() => {
    let live = true
    loadBackend().then((b) => live && setBackend(b))
    return () => {
      live = false
    }
  }, [])

  React.useEffect(() => {
    if (!backend) return
    return backend.onAuth((user) => {
      // Another account, or none: the GA4 token was for someone else.
      if (!user || gaStored()?.email !== user.email) gaForget()
      setNotAdmin(false)
      setAuth(user ? { status: "signedIn", user } : { status: "signedOut", user: null })
    })
  }, [backend])

  const email = auth.user?.email
  const denied = React.useCallback(() => setNotAdmin(true), [])
  const session = (k: ListKey) => (email ? `${email}#${retries[k]}` : null)
  const lists: Lists = {
    feedback: useLive("feedback", backend, session("feedback"), denied),
    importIssues: useLive("importIssues", backend, session("importIssues"), denied),
    importFiles: useLive("importFiles", backend, session("importFiles"), denied),
    apps: useLive("apps", backend, session("apps"), denied),
    blocked: useLive("blocked", backend, session("blocked"), denied),
    hiddenLogos: useLive("hiddenLogos", backend, session("hiddenLogos"), denied),
  }

  const signIn = React.useCallback(async () => {
    if (!backend) return
    setSignInError("")
    setSigningIn(true)
    try {
      await backend.signIn()
    } catch (e) {
      const code = (e as { code?: string }).code
      if (code !== "auth/popup-closed-by-user" && code !== "auth/cancelled-popup-request") {
        setSignInError(`Couldn't sign in: ${code || (e as Error).message}`)
      }
    } finally {
      setSigningIn(false)
    }
  }, [backend])

  const signOut = React.useCallback(async () => {
    gaForget()
    await backend?.signOut()
  }, [backend])

  const switchAccount = React.useCallback(async () => {
    await signOut()
    await signIn()
  }, [signIn, signOut])

  const retry = React.useCallback((key: ListKey) => setRetries((r) => ({ ...r, [key]: r[key] + 1 })), [])

  const { feedback, importIssues, importFiles, apps, blocked, hiddenLogos } = lists
  const value = React.useMemo<AdminContextValue>(
    () => ({
      feedback, importIssues, importFiles, apps, blocked, hiddenLogos,
      backend, auth, notAdmin, signInError, signingIn, signIn, signOut, switchAccount, retry,
    }),
    [feedback, importIssues, importFiles, apps, blocked, hiddenLogos, backend, auth, notAdmin, signInError, signingIn, signIn, signOut, switchAccount, retry],
  )

  return <AdminContext.Provider value={value}>{children}</AdminContext.Provider>
}

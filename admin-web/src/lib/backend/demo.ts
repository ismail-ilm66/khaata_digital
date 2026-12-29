"use client"

// Demo backend: invented fixtures in memory, no network. Built only when
// NEXT_PUBLIC_ADMIN_DEMO=1. The URL picks a state for screenshots:
//   ?state=loading|empty|error   lists never load / are empty / fail
//   ?auth=signedout|notadmin     the sign-in or "not an admin" screen
//   ?ga=off|ended|disabled|dimension   Insights without GA4, or an error
//   ?theme=dark|light

import type { AdminUser, BlockedSender, Feedback, ImportFile, ImportIssue, Message, PromotedApp } from "@/lib/types"
import { gaStore, gaStored } from "@/lib/ga"
import type { AdminBackend, OnData, OnError, Unsubscribe } from "./types"
import { demoData, demoReport } from "./demo-fixtures"

const USER: AdminUser = { email: "admin@example.com", name: "Admin" }
const wait = (ms: number) => new Promise((r) => setTimeout(r, ms))

type Keys = "feedback" | "importIssues" | "importFiles" | "apps" | "blocked" | "hiddenLogos"

export function createDemoBackend(): AdminBackend {
  const q = new URLSearchParams(window.location.search)
  const state = q.get("state")
  const authMode = q.get("auth")
  const gaMode = q.get("ga")

  const db = demoData()
  if (state === "empty") {
    db.feedback = []
    db.importIssues = []
    db.importFiles = []
    db.apps = []
    db.blocked = []
    db.hiddenLogos = []
  }

  let user: AdminUser | null = authMode === "signedout" ? null : USER
  const authListeners = new Set<(u: AdminUser | null) => void>()
  const listeners: Record<Keys, Set<() => void>> = {
    feedback: new Set(), importIssues: new Set(), importFiles: new Set(), apps: new Set(), blocked: new Set(), hiddenLogos: new Set(),
  }
  const threadListeners = new Map<string, Set<() => void>>()
  const emit = (k: Keys) => listeners[k].forEach((f) => f())
  const emitThread = (id: string) => threadListeners.get(id)?.forEach((f) => f())

  // Connected to GA4 with 47 minutes left, unless the URL says otherwise.
  if (gaMode !== "off" && !gaStored()) {
    gaStore({ token: "demo-token", email: USER.email, exp: gaMode === "ended" ? 0 : Date.now() + 47 * 60000 + 30000 })
  }

  function watch<T>(k: Keys, get: () => T, onData: OnData<T>, onError: OnError): Unsubscribe {
    let live = true
    const push = () => live && onData(structuredClone(get()))
    const timer = setTimeout(() => {
      if (!live || state === "loading") return
      if (authMode === "notadmin") return onError({ code: "permission-denied", message: "Missing or insufficient permissions." })
      if (state === "error") return onError({ code: "unavailable", message: "Failed to get document because the client is offline." })
      listeners[k].add(push)
      push()
    }, 350)
    return () => {
      live = false
      clearTimeout(timer)
      listeners[k].delete(push)
    }
  }

  const fb = (id: string) => {
    const m = db.feedback.find((x) => x.id === id)
    if (!m) throw { code: "not-found", message: "No such conversation." }
    return m
  }
  const now = () => Date.now()

  return {
    demo: true,

    onAuth(cb) {
      authListeners.add(cb)
      const t = setTimeout(() => cb(user), 150)
      return () => {
        clearTimeout(t)
        authListeners.delete(cb)
      }
    },
    async signIn() {
      await wait(300)
      user = USER
      authListeners.forEach((f) => f(user))
    },
    async signOut() {
      user = null
      authListeners.forEach((f) => f(null))
    },

    watchFeedback: (onData: OnData<Feedback[]>, onError) =>
      watch("feedback", () => [...db.feedback].sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0)), onData, onError),
    watchImportIssues: (onData: OnData<ImportIssue[]>, onError) => watch("importIssues", () => db.importIssues, onData, onError),
    watchImportFiles: (onData: OnData<ImportFile[]>, onError) => watch("importFiles", () => db.importFiles, onData, onError),
    watchApps: (onData: OnData<PromotedApp[]>, onError) => watch("apps", () => db.apps, onData, onError),
    watchBlocked: (onData: OnData<BlockedSender[]>, onError) => watch("blocked", () => db.blocked, onData, onError),
    watchHiddenLogos: (onData: OnData<string[]>, onError) => watch("hiddenLogos", () => db.hiddenLogos, onData, onError),
    watchThread(id, onData: OnData<Message[]>, onError) {
      let live = true
      const push = () => live && onData(structuredClone(db.threads[id] || []))
      const set = threadListeners.get(id) ?? new Set()
      threadListeners.set(id, set)
      const timer = setTimeout(() => {
        if (!live) return
        if (state === "error") return onError({ code: "unavailable", message: "The client is offline." })
        set.add(push)
        push()
      }, 250)
      return () => {
        live = false
        clearTimeout(timer)
        set.delete(push)
      }
    },

    async sendReply(m, text) {
      await wait(500)
      if (text.includes("#fail")) throw { code: "permission-denied", message: "Missing or insufficient permissions." }
      const t = now()
      ;(db.threads[m.id] ||= []).push({ id: `demo_m${t}`, from: "team", text, createdAt: t })
      Object.assign(fb(m.id), { status: "replied", lastTeamAt: t, teamCount: (fb(m.id).teamCount || 0) + 1, ...(m.seenAt ? {} : { seenAt: t }) })
      emitThread(m.id)
      emit("feedback")
    },
    async deleteMessage(id, mid) {
      await wait(250)
      db.threads[id] = (db.threads[id] || []).filter((x) => x.id !== mid)
      emitThread(id)
    },
    async markSeen(id) {
      await wait(200)
      Object.assign(fb(id), { status: "seen", seenAt: now() })
      emit("feedback")
    },
    async markUnseen(id) {
      await wait(200)
      const m = fb(id)
      delete m.status
      delete m.seenAt
      emit("feedback")
    },
    async resolve(id, resolution) {
      await wait(200)
      Object.assign(fb(id), { done: true, resolution })
      emit("feedback")
    },
    async reopen(id) {
      await wait(200)
      const m = fb(id)
      m.done = false
      delete m.resolution
      emit("feedback")
    },
    async deleteFeedback(id) {
      await wait(300)
      db.feedback = db.feedback.filter((x) => x.id !== id)
      delete db.threads[id]
      emit("feedback")
    },
    async block(sender, text) {
      await wait(250)
      db.blocked = [...db.blocked.filter((b) => b.id !== sender), { id: sender, note: String(text || "").slice(0, 60), createdAt: now() }]
      emit("blocked")
    },
    async unblock(sender) {
      await wait(250)
      db.blocked = db.blocked.filter((b) => b.id !== sender)
      emit("blocked")
    },

    async setImportIssueDone(id, done) {
      await wait(200)
      db.importIssues = db.importIssues.map((m) => (m.id === id ? { ...m, done } : m))
      emit("importIssues")
    },
    async deleteImportIssue(id) {
      await wait(250)
      db.importIssues = db.importIssues.filter((m) => m.id !== id)
      emit("importIssues")
    },
    async downloadFile(file, onProgress) {
      const n = file.chunks || 1
      for (let i = 0; i < n; i++) {
        onProgress(i, n)
        await wait(400)
      }
      onProgress(n, n)
      return new Blob([`Demo file ${file.name}: invented content, not a real upload.\n`], { type: "text/plain" })
    },
    async deleteFile(file, onProgress) {
      onProgress(0, 2)
      await wait(400)
      onProgress(1, 2)
      await wait(400)
      db.importFiles = db.importFiles.filter((f) => f.id !== file.id)
      onProgress(2, 2)
      emit("importFiles")
      return { chunks: file.chunks || 1 }
    },

    async saveApp(id, app) {
      await wait(300)
      if (id) db.apps = db.apps.map((a) => (a.id === id ? { id, ...app } : a))
      else db.apps = [...db.apps, { id: `demo_app_${now()}`, ...app }]
      emit("apps")
    },
    async setAppVisible(id, visible) {
      await wait(200)
      db.apps = db.apps.map((a) => (a.id === id ? { ...a, visible } : a))
      emit("apps")
    },
    async deleteApp(id) {
      await wait(250)
      db.apps = db.apps.filter((a) => a.id !== id)
      emit("apps")
    },
    async saveHiddenLogos(keys) {
      await wait(300)
      db.hiddenLogos = keys
      emit("hiddenLogos")
    },

    async connectAnalytics() {
      await wait(600)
      return { token: "demo-token", email: USER.email, exp: Date.now() + 60 * 60000 }
    },
    async analyticsFetch(method, body) {
      await wait(500)
      const json = (status: number, b: unknown) => new Response(JSON.stringify(b), { status, headers: { "Content-Type": "application/json" } })
      if (gaMode === "disabled") {
        return json(403, {
          error: {
            message: "Google Analytics Data API has not been used in project 000000000000 before or it is disabled.",
            details: [{ reason: "SERVICE_DISABLED", metadata: { activationUrl: "https://console.cloud.google.com/apis/library/analyticsdata.googleapis.com" } }],
          },
        })
      }
      const b = body as { requests?: unknown[] }
      const reqs = method === "batchRunReports" ? b.requests || [] : [body]
      const bad = (r: unknown) => gaMode === "dimension" && JSON.stringify(r).includes("customEvent:via")
      if (reqs.some(bad)) {
        return json(400, { error: { message: "Field customEvent:via is not a valid dimension. For a list of valid dimensions and metrics, see https://developers.google.com/analytics." } })
      }
      const reports = reqs.map((r) => demoReport(r as Parameters<typeof demoReport>[0]))
      return json(200, method === "batchRunReports" ? { reports } : reports[0])
    },
  }
}

import type {
  AdminError,
  AdminUser,
  BlockedSender,
  Feedback,
  ImportFile,
  ImportIssue,
  Message,
  PromotedApp,
  PromotedAppInput,
  Resolution,
} from "@/lib/types"

export type Unsubscribe = () => void
export type OnData<T> = (data: T) => void
export type OnError = (e: AdminError) => void

/** Progress of a multi-step file job: done of total steps. */
export type OnProgress = (done: number, total: number) => void

export interface GaToken {
  token: string
  email: string
  /** When Google says it runs out, in ms. */
  exp: number
}

/**
 * Everything the admin reads and writes. The Firebase implementation talks
 * to kharcha-app-82fd3; the demo one (NEXT_PUBLIC_ADMIN_DEMO=1) serves
 * invented fixtures, so the UI can be built and screenshotted without
 * signing in or touching real data.
 */
export interface AdminBackend {
  readonly demo: boolean

  // ── Auth ──
  onAuth(cb: (user: AdminUser | null) => void): Unsubscribe
  signIn(): Promise<void>
  signOut(): Promise<void>

  // ── Live lists ──
  /** createdAt desc, limit 1000. */
  watchFeedback(onData: OnData<Feedback[]>, onError: OnError): Unsubscribe
  /** createdAt desc, limit 1000. */
  watchImportIssues(onData: OnData<ImportIssue[]>, onError: OnError): Unsubscribe
  /** createdAt desc, limit 200. */
  watchImportFiles(onData: OnData<ImportFile[]>, onError: OnError): Unsubscribe
  /** Unsorted; the UI sorts by order, then name. */
  watchApps(onData: OnData<PromotedApp[]>, onError: OnError): Unsubscribe
  watchBlocked(onData: OnData<BlockedSender[]>, onError: OnError): Unsubscribe
  /** config/logos.hidden */
  watchHiddenLogos(onData: OnData<string[]>, onError: OnError): Unsubscribe
  /** One conversation's messages, oldest first; only while it's open. */
  watchThread(feedbackId: string, onData: OnData<Message[]>, onError: OnError): Unsubscribe

  // ── Feedback ──
  /** One batch: the message, status replied, lastTeamAt, teamCount + 1, seenAt if unseen. */
  sendReply(fb: Feedback, text: string): Promise<void>
  deleteMessage(feedbackId: string, messageId: string): Promise<void>
  markSeen(id: string): Promise<void>
  markUnseen(id: string): Promise<void>
  resolve(id: string, resolution: Resolution): Promise<void>
  reopen(id: string): Promise<void>
  /** The conversation and its messages, in one batch. */
  deleteFeedback(id: string): Promise<void>
  block(sender: string, text: string): Promise<void>
  unblock(sender: string): Promise<void>

  // ── Imports ──
  setImportIssueDone(id: string, done: boolean): Promise<void>
  deleteImportIssue(id: string): Promise<void>
  /** The file's chunks, ordered by i, as one Blob. */
  downloadFile(file: ImportFile, onProgress: OnProgress): Promise<Blob>
  /** Every chunk, then the file, in one batch. Resolves with how many chunks were found. */
  deleteFile(file: ImportFile, onProgress: OnProgress): Promise<{ chunks: number }>

  // ── Our apps, bank logos ──
  saveApp(id: string | null, app: PromotedAppInput): Promise<void>
  setAppVisible(id: string, visible: boolean): Promise<void>
  deleteApp(id: string): Promise<void>
  saveHiddenLogos(keys: string[]): Promise<void>

  // ── Google Analytics (Insights) ──
  /** Asks Google for analytics.readonly over the signed-in account. */
  connectAnalytics(): Promise<GaToken>
  /** POST to the GA4 Data API (runReport / batchRunReports). */
  analyticsFetch(method: string, body: unknown, token: string): Promise<Response>
}

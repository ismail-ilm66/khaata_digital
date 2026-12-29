// The admin's view of the Firestore data (firestore.rules is the source of
// truth for the fields). Times are milliseconds since the epoch: a server
// timestamp still on its way reads as Firestore's local estimate, and a
// missing one as null.

export type Millis = number | null

export type FeedbackKind = "idea" | "problem" | "other"
export type Resolution = "fixed" | "added" | "closed"

/** Send feedback (DECISIONS #182) with replies (#197). */
export interface Feedback {
  id: string
  kind: FeedbackKind | string
  text: string
  contact?: string
  appVersion?: string
  system?: string
  language?: string
  country?: string
  createdAt: Millis
  /** Random per-install key; missing on 1.0.11+19 and older. */
  sender?: string
  done?: boolean
  resolution?: Resolution | string
  status?: "seen" | "replied" | string
  seenAt?: Millis
  lastUserAt?: Millis
  lastTeamAt?: Millis
  userCount?: number
  teamCount?: number
}

export interface Message {
  id: string
  from: "team" | "user" | string
  text: string
  createdAt: Millis
}

export type ImportProblem = "failed" | "unreadable" | "empty" | "partial"

/** Why an import didn't fully work (#189): the file's shape only. */
export interface ImportIssue {
  id: string
  problem: ImportProblem | string
  step: string
  reason?: string
  format?: string
  extension?: string
  sheets?: string[]
  header?: string[]
  headerRow?: number
  rows?: number
  records?: number
  unreadable?: number
  unpaired?: number
  appVersion?: string
  system?: string
  language?: string
  country?: string
  createdAt: Millis
  done?: boolean
}

/** A file a user agreed to send (#200); its bytes are in chunks/{i}. */
export interface ImportFile {
  id: string
  name?: string
  extension?: string
  size?: number
  chunks?: number
  issueId?: string
  format?: string
  appVersion?: string
  createdAt: Millis
}

export type Lang = "en" | "ur" | "hi" | "ne" | "bn"
export type Localised = string | Partial<Record<Lang, string>>

/** One of the team's other apps on More (#191). */
export interface PromotedApp {
  id: string
  name?: Localised
  tagline?: Localised
  icon?: string
  android?: string
  ios?: string
  order?: number
  visible?: boolean
}

export interface PromotedAppInput {
  name: Partial<Record<Lang, string>>
  tagline: Partial<Record<Lang, string>>
  icon: string
  android: string
  ios: string
  order: number
  visible: boolean
}

/** blocked/{sender} (#197). */
export interface BlockedSender {
  id: string
  note?: string
  createdAt: Millis
}

export interface AdminUser {
  email: string
  name?: string
  photoURL?: string
}

/** An error as the UI shows it: Firestore's code when there is one. */
export interface AdminError {
  code?: string
  message: string
}

export function toAdminError(e: unknown): AdminError {
  if (e && typeof e === "object") {
    const o = e as { code?: unknown; message?: unknown }
    return {
      code: typeof o.code === "string" ? o.code : undefined,
      message: typeof o.message === "string" ? o.message : String(e),
    }
  }
  return { message: String(e) }
}

/** "permission-denied", or the message: what today's admin showed. */
export const errorText = (e: AdminError) => e.code || e.message

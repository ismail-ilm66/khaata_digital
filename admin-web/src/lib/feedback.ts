// Feedback status, exactly as admin/index.html decides it (DECISIONS #197).

import type { Feedback, ImportIssue, Resolution } from "@/lib/types"

const ms = (t: number | null | undefined) => t ?? 0

/** Seen: marked by the button, or replied to (never just by opening). */
export const isSeen = (m: Feedback) => !!(m.seenAt || m.status === "seen" || m.status === "replied")

/** The user wrote after the team's last reply. */
export const isWaiting = (m: Feedback) => !!m.lastUserAt && (!m.lastTeamAt || ms(m.lastUserAt) > ms(m.lastTeamAt))

/** A waiting conversation is pending even when marked done. */
export const isPendingFeedback = (m: Feedback) => !m.done || isWaiting(m)
export const isPendingIssue = (m: ImportIssue) => !m.done

/** Waiting conversations first, most recent reply on top; then newest first. */
export const waitingFirst = (m: Feedback) => (isWaiting(m) ? ms(m.lastUserAt) + 1e15 : ms(m.createdAt))

export type FeedbackState = "waiting" | "done" | "replied" | "seen" | "new"

/** The one state a row shows. */
export function feedbackState(m: Feedback): FeedbackState {
  if (isWaiting(m)) return "waiting"
  if (m.done) return "done"
  if (m.status === "replied") return "replied"
  if (isSeen(m)) return "seen"
  return "new"
}

export const kindName: Record<string, string> = { idea: "Idea", problem: "Problem", other: "Other" }
export const resolutionName: Record<string, string> = { fixed: "Fixed", added: "Added", closed: "Closed" }

/** The resolution a kind is usually closed with: E, and the main button. */
export function defaultResolution(m: Feedback): Resolution {
  return m.kind === "problem" ? "fixed" : m.kind === "idea" ? "added" : "closed"
}

export const resolutionAction: Record<Resolution, string> = { fixed: "Mark fixed", added: "Mark added", closed: "Close" }

/** The resolutions offered for this kind (today: fixed for problems, added for ideas, close for all). */
export function resolutionsFor(m: Feedback): Resolution[] {
  return [...(m.kind === "problem" ? (["fixed"] as const) : []), ...(m.kind === "idea" ? (["added"] as const) : []), "closed"]
}

export type ContactLink =
  | { type: "email"; href: string; label: string; contact: string }
  | { type: "whatsapp"; href: string; label: string; contact: string }
  | { type: "text"; contact: string }

/**
 * An email gets a mail reply, a phone number a WhatsApp chat (a
 * Pakistani 03… number gets 92). Anything else is just shown.
 */
export function replyLink(m: Pick<Feedback, "contact" | "country">): ContactLink | null {
  const c = (m.contact || "").trim()
  if (!c) return null
  if (/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(c)) {
    return {
      type: "email",
      contact: c,
      label: "Reply by email",
      href: `mailto:${encodeURIComponent(c)}?subject=${encodeURIComponent("Your Kharcha feedback")}`,
    }
  }
  let digits = c.replace(/\D/g, "")
  if (/^[+\d\s().-]+$/.test(c) && digits.length >= 7 && digits.length <= 15) {
    if (digits.startsWith("00")) digits = digits.slice(2)
    else if (digits.startsWith("0") && (m.country === "PK" || /^03\d{9}$/.test(digits))) digits = "92" + digits.slice(1)
    return { type: "whatsapp", contact: c, label: "Reply on WhatsApp", href: `https://wa.me/${digits}` }
  }
  return { type: "text", contact: c }
}

/** Two letters for an avatar: "ayesha.k@…" → AK, "0300…" → 03; none when anonymous. */
export function initials(contact?: string) {
  const c = (contact || "").trim()
  if (!c) return ""
  if (/^[+\d\s().-]+$/.test(c)) return c.replace(/\D/g, "").slice(0, 2)
  const local = c.split("@")[0]
  const parts = local.split(/[._\-\s]+/).filter(Boolean)
  const s = parts.length > 1 ? parts[0][0] + parts[1][0] : local.slice(0, 2)
  return s.toUpperCase()
}

export const MAX_REPLY = 2000

/** What search looks at, as today: the text and the contact. */
export const feedbackSearchText = (m: Feedback) => `${m.text} ${m.contact ?? ""}`.toLowerCase()

export const OLD_VERSION_NOTE =
  "Sent from version 1.0.11+19 or older: a reply is saved here, but they won't see it in the app. To reach them, use email or WhatsApp if they left a contact."

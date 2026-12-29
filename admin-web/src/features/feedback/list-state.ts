"use client"

import * as React from "react"

import { useAdmin } from "@/components/admin/admin-provider"
import { feedbackSearchText, isPendingFeedback, isSeen, waitingFirst } from "@/lib/feedback"
import { createStore } from "@/lib/store"
import type { Feedback } from "@/lib/types"

export type StateTab = "pending" | "done" | "all"
export type KindFilter = "all" | "idea" | "problem" | "other"
export type SeenFilter = "all" | "unseen" | "seen"
export type FeedbackSort = "waiting" | "newest" | "oldest"

export const feedbackFilters = createStore({
  tab: "pending" as StateTab,
  kind: "all" as KindFilter,
  seen: "all" as SeenFilter,
  sort: "waiting" as FeedbackSort,
  text: "",
})

export const kindOptions = [
  ["all", "All kinds"],
  ["idea", "Ideas"],
  ["problem", "Problems"],
  ["other", "Other"],
] as const

export const seenOptions = [
  ["all", "Seen or not"],
  ["unseen", "Not seen"],
  ["seen", "Seen"],
] as const

export const sortOptions = [
  ["waiting", "Waiting first"],
  ["newest", "Newest first"],
  ["oldest", "Oldest first"],
] as const

/** The Feedback list as filtered and sorted now; the conversation's ↑ ↓ follow it. */
export function useFeedbackList() {
  const { feedback } = useAdmin()
  const [f] = feedbackFilters.useStore()
  return React.useMemo(() => {
    const items = feedback.data
    const pending = items.filter(isPendingFeedback).length
    const text = f.text.trim().toLowerCase()
    const shown = items.filter(
      (m) =>
        (f.tab === "all" || (f.tab === "pending") === isPendingFeedback(m)) &&
        (f.kind === "all" || m.kind === f.kind) &&
        (f.seen === "all" || (f.seen === "seen") === isSeen(m)) &&
        (!text || feedbackSearchText(m).includes(text)),
    )
    const t = (m: Feedback) => m.createdAt ?? Number.MAX_SAFE_INTEGER
    const sorted = [...shown].sort((a, b) =>
      f.sort === "waiting" ? waitingFirst(b) - waitingFirst(a) : f.sort === "newest" ? t(b) - t(a) : t(a) - t(b),
    )
    const filtered = f.kind !== "all" || f.seen !== "all" || !!text
    return { live: feedback, filters: f, rows: sorted, counts: { pending, done: items.length - pending, all: items.length }, filtered }
  }, [feedback, f])
}

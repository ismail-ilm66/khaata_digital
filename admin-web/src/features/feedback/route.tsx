"use client"

import { useSearchParams } from "next/navigation"

import { Conversation } from "./conversation"
import { FeedbackList } from "./feedback-list"

/** /feedback/ is the list; /feedback/?id=… one conversation (a static export has no [id] pages). */
export function FeedbackRoute() {
  const id = useSearchParams().get("id")
  return id ? <Conversation id={id} /> : <FeedbackList />
}

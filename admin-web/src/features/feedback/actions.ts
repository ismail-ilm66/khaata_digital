"use client"

import * as React from "react"

import { useAdmin, useBackend } from "@/components/admin/admin-provider"
import { run, useConfirm } from "@/components/admin/confirm"
import { resolutionName } from "@/lib/feedback"
import type { Feedback, Message, Resolution } from "@/lib/types"

const quote = (s: string, n = 48) => `“${s.length > n ? `${s.slice(0, n).trimEnd()}…` : s}”`

/** Every feedback write, with its confirm and its toast. */
export function useFeedbackActions() {
  const backend = useBackend()
  const confirm = useConfirm()
  const { blocked } = useAdmin()
  const blockedIds = React.useMemo(() => new Set(blocked.data.map((b) => b.id)), [blocked.data])

  return React.useMemo(
    () => ({
      isBlocked: (m: Feedback) => !!m.sender && blockedIds.has(m.sender),

      markSeen: (m: Feedback) =>
        run(() => backend.markSeen(m.id), {
          success: "Marked seen",
          failure: "Couldn't mark it seen",
          undo: () => backend.markUnseen(m.id),
        }),
      markUnseen: (m: Feedback) =>
        run(() => backend.markUnseen(m.id), { success: "Marked unseen", failure: "Couldn't mark it unseen" }),
      resolve: (m: Feedback, r: Resolution) =>
        run(() => backend.resolve(m.id, r), {
          success: r === "closed" ? "Closed" : `Marked ${resolutionName[r].toLowerCase()}`,
          description: `${quote(m.text)} moved to Done.`,
          failure: "Couldn't save",
          undo: () => backend.reopen(m.id),
        }),
      reopen: (m: Feedback) =>
        run(() => backend.reopen(m.id), { success: "Back to pending", description: quote(m.text), failure: "Couldn't save" }),

      remove: async (m: Feedback, replies: number) => {
        const ok = await confirm({
          title: "Delete this conversation?",
          description: `The message${replies ? ` and its ${replies === 1 ? "reply" : `${replies} replies`}` : ""} are deleted for good. ${
            m.sender ? "They won't see your replies in the app any more." : "It can't be brought back."
          }`,
          action: "Delete conversation",
        })
        if (!ok) return false
        return run(() => backend.deleteFeedback(m.id), { success: "Conversation deleted", failure: "Couldn't delete it" })
      },

      block: async (m: Feedback) => {
        if (!m.sender) return false
        const ok = await confirm({
          title: "Block this sender?",
          description: "Their new messages and replies will be refused. You can unblock them later.",
          action: "Block sender",
        })
        if (!ok) return false
        return run(() => backend.block(m.sender!, m.text), {
          success: "Sender blocked",
          failure: "Couldn't block them",
          undo: () => backend.unblock(m.sender!),
        })
      },
      unblock: (sender: string, note?: string) =>
        run(() => backend.unblock(sender), {
          success: "Sender unblocked",
          description: "They can send feedback and replies again.",
          failure: "Couldn't unblock them",
          undo: () => backend.block(sender, note || ""),
        }),

      deleteReply: async (m: Feedback, msg: Message) => {
        const ok = await confirm({
          title: "Delete this reply?",
          description: "They won't see it in the app any more.",
          action: "Delete reply",
        })
        if (!ok) return false
        return run(() => backend.deleteMessage(m.id, msg.id), { success: "Reply deleted", failure: "Couldn't delete the reply" })
      },
    }),
    [backend, confirm, blockedIds],
  )
}

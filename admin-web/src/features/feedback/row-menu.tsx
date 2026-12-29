"use client"

import { BanIcon, CheckIcon, EllipsisIcon, EyeIcon, EyeOffIcon, MessageSquareIcon, RotateCcwIcon, Trash2Icon, UserCheckIcon, XIcon } from "lucide-react"

import { Button } from "@/components/ui/button"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"
import { isSeen, resolutionAction, resolutionsFor } from "@/lib/feedback"
import type { Feedback } from "@/lib/types"
import { useFeedbackActions } from "./actions"

/** Today's buttons for a message, in one menu: seen, resolve or reopen, block, delete. */
export function FeedbackMenu({
  m,
  onOpen,
  withBlock,
  trigger,
  align = "end",
}: {
  m: Feedback
  onOpen?: () => void
  withBlock?: boolean
  trigger?: React.ReactNode
  align?: "start" | "end"
}) {
  const a = useFeedbackActions()
  const blocked = a.isBlocked(m)
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild onClick={(e) => e.stopPropagation()}>
        {trigger ?? (
          <Button variant="ghost" size="icon-sm" aria-label="More actions" className="text-muted-foreground">
            <EllipsisIcon />
          </Button>
        )}
      </DropdownMenuTrigger>
      <DropdownMenuContent align={align} className="min-w-48" onClick={(e) => e.stopPropagation()}>
        {onOpen && (
          <DropdownMenuItem onSelect={onOpen}>
            <MessageSquareIcon />
            Open and reply
          </DropdownMenuItem>
        )}
        {!isSeen(m) ? (
          <DropdownMenuItem onSelect={() => a.markSeen(m)}>
            <EyeIcon />
            Mark seen
          </DropdownMenuItem>
        ) : m.status === "seen" ? (
          <DropdownMenuItem onSelect={() => a.markUnseen(m)}>
            <EyeOffIcon />
            Mark unseen
          </DropdownMenuItem>
        ) : null}
        {m.done ? (
          <DropdownMenuItem onSelect={() => a.reopen(m)}>
            <RotateCcwIcon />
            Mark pending
          </DropdownMenuItem>
        ) : (
          resolutionsFor(m).map((r) => (
            <DropdownMenuItem key={r} onSelect={() => a.resolve(m, r)}>
              {r === "closed" ? <XIcon /> : <CheckIcon />}
              {resolutionAction[r]}
            </DropdownMenuItem>
          ))
        )}
        {withBlock && m.sender && (
          <>
            <DropdownMenuSeparator />
            {blocked ? (
              <DropdownMenuItem onSelect={() => a.unblock(m.sender!, m.text)}>
                <UserCheckIcon />
                Unblock sender
              </DropdownMenuItem>
            ) : (
              <DropdownMenuItem variant="destructive" onSelect={() => a.block(m)}>
                <BanIcon />
                Block sender
              </DropdownMenuItem>
            )}
          </>
        )}
        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" onSelect={() => a.remove(m, (m.userCount || 0) + (m.teamCount || 0))}>
          <Trash2Icon />
          Delete conversation
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

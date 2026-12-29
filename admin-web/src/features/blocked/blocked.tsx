"use client"

import Link from "next/link"
import { BanIcon, UserCheckIcon } from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { EmptyState, ErrorState, PageHeader, SkeletonRows } from "@/components/admin/bits"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { useFeedbackActions } from "@/features/feedback/actions"
import { conversationHref } from "@/features/feedback/feedback-list"
import { ago, dateTime, plural } from "@/lib/format"

/** blocked/{sender}: who can't send feedback or replies (#197). */
export function BlockedSenders() {
  const { blocked, feedback, retry } = useAdmin()
  const a = useFeedbackActions()
  const rows = [...blocked.data].sort((x, y) => (y.createdAt ?? 0) - (x.createdAt ?? 0))
  const convos = (sender: string) => feedback.data.filter((m) => m.sender === sender)

  let body: React.ReactNode
  if (blocked.status === "loading") body = <SkeletonRows rows={3} />
  else if (blocked.status === "error" && !rows.length)
    body = <ErrorState title="Couldn't load blocked senders" error={blocked.error!} onRetry={() => retry("blocked")} />
  else if (!rows.length)
    body = (
      <EmptyState icon={BanIcon} title="No one is blocked">
        Block a sender from their conversation&apos;s details. Their new messages and replies are refused until you unblock them.
      </EmptyState>
    )
  else
    body = (
      <table className="w-full table-fixed border-separate border-spacing-0 text-[13.5px]">
        <colgroup>
          <col className="w-[210px] max-md:w-[140px]" />
          <col />
          <col className="w-[150px] max-md:w-0" />
          <col className="w-[130px]" />
        </colgroup>
        <thead>
          <tr className="[&>th]:h-[38px] [&>th]:border-b [&>th]:px-3 [&>th]:text-left [&>th]:text-[12.5px] [&>th]:font-semibold [&>th]:text-muted-foreground">
            <th className="pl-4!">Sender</th>
            <th>Note (their first words)</th>
            <th className="max-md:hidden">Blocked</th>
            <th />
          </tr>
        </thead>
        <tbody>
          {rows.map((b) => {
            const c = convos(b.id)
            return (
              <tr key={b.id} className="[&>td]:h-[56px] [&>td]:border-b [&>td]:px-3 [&:last-child>td]:border-b-0">
                <td className="pl-4!">
                  <div className="truncate font-mono text-[12.5px]" title={b.id}>
                    {b.id}
                  </div>
                  {c.length > 0 && (
                    <Link href={conversationHref(c[0].id)} className="text-xs text-primary hover:underline">
                      {plural(c.length, "conversation", "conversations")}
                    </Link>
                  )}
                </td>
                <td>
                  <div className="truncate text-muted-foreground" title={b.note}>
                    {b.note ? `“${b.note}”` : "–"}
                  </div>
                </td>
                <td className="text-muted-foreground max-md:hidden" title={dateTime(b.createdAt)}>
                  {ago(b.createdAt)}
                </td>
                <td className="pr-4! text-right">
                  <Button variant="outline" size="sm" onClick={() => a.unblock(b.id, b.note)}>
                    <UserCheckIcon />
                    Unblock
                  </Button>
                </td>
              </tr>
            )
          })}
        </tbody>
      </table>
    )

  return (
    <PageFrame crumbs={[{ label: "App" }, { label: "Blocked senders" }]}>
      <PageHeader
        title="Blocked senders"
        description="Their new messages and replies are refused by Firestore. The note is the first 60 characters of the message they were blocked from."
      />
      <div className="overflow-hidden rounded-xl border bg-card shadow-sm">{body}</div>
    </PageFrame>
  )
}

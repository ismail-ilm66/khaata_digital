"use client"

import { useRouter } from "next/navigation"
import { CheckCheckIcon, InboxIcon, MessageSquareIcon, SearchXIcon } from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { Avatar, EmptyState, ErrorState, KindBadge, KindIcon, PageHeader, SkeletonRows, StatusLabel } from "@/components/admin/bits"
import { FilterMenu, KeyHints, SearchBox, Segmented, SortMenu, useListSelection } from "@/components/admin/list-controls"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { useHotkeys } from "@/hooks/use-hotkeys"
import { defaultResolution, feedbackState, initials, isPendingFeedback } from "@/lib/feedback"
import { ago, dateTime, plural } from "@/lib/format"
import type { Feedback } from "@/lib/types"
import { cn } from "@/lib/utils"
import { useFeedbackActions } from "./actions"
import { feedbackFilters, kindOptions, seenOptions, sortOptions, useFeedbackList } from "./list-state"
import { FeedbackMenu } from "./row-menu"

export const conversationHref = (id: string) => `/feedback/?id=${encodeURIComponent(id)}`

const bold = (m: Feedback) => {
  const s = feedbackState(m)
  return s === "new" || s === "waiting"
}

const replies = (m: Feedback) => (m.userCount || 0) + (m.teamCount || 0)
const repliesTitle = (m: Feedback) =>
  [m.userCount ? plural(m.userCount, "reply from them", "replies from them") : "", m.teamCount ? `${m.teamCount} from you` : ""]
    .filter(Boolean)
    .join(" · ")

export function FeedbackList() {
  const router = useRouter()
  const { retry } = useAdmin()
  const { live, filters: f, rows, counts, filtered } = useFeedbackList()
  const set = feedbackFilters.set
  const actions = useFeedbackActions()
  const sel = useListSelection(rows)
  const open = (m: Feedback) => router.push(conversationHref(m.id))

  useHotkeys({
    j: () => sel.move(1),
    k: () => sel.move(-1),
    Enter: () => sel.selected && open(sel.selected),
    e: () => {
      const m = sel.selected
      if (!m) return
      if (m.done) void actions.reopen(m)
      else void actions.resolve(m, defaultResolution(m))
    },
  })

  const loading = live.status === "loading"
  const tabs = [
    { value: "pending" as const, label: "Pending", count: loading ? null : counts.pending },
    { value: "done" as const, label: "Done", count: loading ? null : counts.done },
    { value: "all" as const, label: "All", count: loading ? null : counts.all },
  ]

  let body: React.ReactNode
  if (loading) body = <SkeletonRows rows={7} />
  else if (live.status === "error" && !live.data.length)
    body = <ErrorState title="Couldn't load feedback" error={live.error!} onRetry={() => retry("feedback")} />
  else if (!live.data.length)
    body = (
      <EmptyState icon={InboxIcon} title="No feedback yet">
        Messages from Send feedback in the app appear here by themselves.
      </EmptyState>
    )
  else if (!rows.length && f.tab === "pending" && !filtered)
    body = (
      <EmptyState
        icon={CheckCheckIcon}
        tone="green"
        title="You're all caught up"
        action={
          <Button variant="outline" size="sm" onClick={() => set({ tab: "done" })}>
            Show done ({counts.done})
          </Button>
        }
      >
        No pending feedback. New messages appear here by themselves, and the sidebar shows a count.
      </EmptyState>
    )
  else if (!rows.length)
    body = (
      <EmptyState
        icon={SearchXIcon}
        title="Nothing matches"
        action={
          <Button variant="outline" size="sm" onClick={() => set({ kind: "all", seen: "all", text: "" })}>
            Clear filters
          </Button>
        }
      >
        No conversation here matches the filters or the search.
      </EmptyState>
    )
  else
    body = (
      <>
        {/* Wide screens: a table. */}
        <table className="hidden w-full table-fixed border-separate border-spacing-0 text-[13.5px] md:table">
          <colgroup>
            <col className="w-[150px]" />
            <col />
            <col className="w-[230px] max-xl:w-[190px]" />
            <col className="w-[76px] max-lg:w-0" />
            <col className="w-[92px]" />
            <col className="w-[48px]" />
          </colgroup>
          <thead>
            <tr className="[&>th]:h-[38px] [&>th]:border-b [&>th]:px-3 [&>th]:text-left [&>th]:text-[12.5px] [&>th]:font-semibold [&>th]:whitespace-nowrap [&>th]:text-muted-foreground">
              <th className="pl-4!">Status</th>
              <th>Message</th>
              <th>From</th>
              <th className="max-lg:hidden">Replies</th>
              <th className="text-right!">Received</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {rows.map((m) => (
              <tr
                key={m.id}
                data-row-id={m.id}
                onClick={() => open(m)}
                className={cn(
                  "group cursor-pointer [&>td]:h-[58px] [&>td]:border-b [&>td]:px-3 [&:last-child>td]:border-b-0 hover:[&>td]:bg-accent/60",
                  sel.selectedId === m.id && "[&>td]:bg-accent",
                  m.done && !isPendingFeedback(m) && "text-muted-foreground",
                )}
              >
                <td className="pl-4!">
                  <StatusLabel m={m} />
                </td>
                <td>
                  <div className="flex min-w-0 items-center gap-2.5">
                    <KindIcon kind={m.kind} />
                    <span className={cn("truncate", bold(m) && "font-bold")} title={m.text}>
                      {m.text}
                    </span>
                  </div>
                </td>
                <td>
                  <div className="flex min-w-0 items-center gap-2.5">
                    <Avatar size="sm" text={initials(m.contact)} />
                    <div className="min-w-0 flex-1 leading-snug">
                      <div className={cn("truncate", !m.contact && "text-muted-foreground")}>{m.contact || "Anonymous"}</div>
                      <div className="truncate text-xs text-muted-foreground">{[m.appVersion, m.country].filter(Boolean).join(" · ")}</div>
                    </div>
                  </div>
                </td>
                <td className="text-muted-foreground max-lg:hidden" title={repliesTitle(m)}>
                  {replies(m) ? (
                    <span className="inline-flex items-center gap-1.5">
                      <MessageSquareIcon className="size-3.5" />
                      <span className="tabular">{replies(m)}</span>
                    </span>
                  ) : null}
                </td>
                <td className="text-right whitespace-nowrap text-muted-foreground" title={dateTime(m.createdAt)}>
                  {ago(m.createdAt)}
                </td>
                <td className="pl-0! text-right">
                  <FeedbackMenu m={m} onOpen={() => open(m)} withBlock />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {/* Phones: cards. */}
        <div className="grid gap-2.5 p-0 md:hidden">
          {rows.map((m) => (
            <button
              key={m.id}
              type="button"
              onClick={() => open(m)}
              className="rounded-xl border bg-card px-3.5 py-3 text-left shadow-sm active:bg-accent"
            >
              <div className="mb-1.5 flex items-center gap-2">
                <StatusLabel m={m} />
                <span className="flex-1" />
                <span className="text-xs text-muted-foreground">{ago(m.createdAt)}</span>
              </div>
              <div className={cn("line-clamp-2 text-sm", bold(m) && "font-bold")}>{m.text}</div>
              <div className="mt-2 flex items-center gap-2 text-xs text-muted-foreground">
                <KindBadge kind={m.kind} />
                <span className="min-w-0 truncate">{m.contact || "Anonymous"}</span>
                <span className="flex-1" />
                {replies(m) ? (
                  <span className="inline-flex items-center gap-1">
                    <MessageSquareIcon className="size-3.5" />
                    {replies(m)}
                  </span>
                ) : null}
              </div>
            </button>
          ))}
        </div>
      </>
    )

  const showTable = !loading && rows.length > 0
  return (
    <PageFrame crumbs={[{ label: "Inbox" }, { label: "Feedback" }]} mobileCount={counts.pending || null}>
      <PageHeader title="Feedback" description="From Send feedback in the app. Your replies show under More → Your messages, live." />
      <div className="mb-3.5 flex flex-wrap items-center gap-2">
        <Segmented value={f.tab} onChange={(tab) => set({ tab })} options={tabs} className="max-md:w-full max-md:[&>button]:flex-1" />
        <SearchBox value={f.text} onChange={(text) => set({ text })} placeholder="Search messages and contacts" className="w-full md:w-[280px]" />
        <FilterMenu label="Kind" value={f.kind} onChange={(kind) => set({ kind })} options={kindOptions} allValue="all" />
        <FilterMenu label="Seen" value={f.seen} onChange={(seen) => set({ seen })} options={seenOptions} allValue="all" />
        <span className="flex-1" />
        <SortMenu value={f.sort} onChange={(sort) => set({ sort })} options={sortOptions} />
      </div>
      <div className={cn(showTable ? "overflow-hidden md:rounded-xl md:border md:bg-card md:shadow-sm" : "overflow-hidden rounded-xl border bg-card shadow-sm")}>
        {body}
      </div>
      {showTable && (
        <div className="mt-3 flex items-center gap-2 text-[12.5px] text-muted-foreground">
          <span>
            {rows.length} of {plural(counts.all, "conversation", "conversations")}
            {f.sort === "waiting" ? " · waiting ones first, then newest" : ""}
          </span>
          <span className="flex-1" />
          <KeyHints hints={[[["J", "K"], "move"], [["↵"], "open"], [["E"], "done"]]} />
        </div>
      )}
    </PageFrame>
  )
}

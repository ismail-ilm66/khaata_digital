"use client"

import * as React from "react"
import Link from "next/link"
import { ArrowRightIcon, CheckCheckIcon, ChevronRightIcon, FileWarningIcon } from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { Avatar, Dot, EmptyState, ErrorState, KindIcon, PageHeader, Panel, Pill } from "@/components/admin/bits"
import { useInsightsAutoload } from "@/components/admin/insights-provider"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { Skeleton } from "@/components/ui/skeleton"
import { conversationHref } from "@/features/feedback/feedback-list"
import { DauChart } from "@/features/insights/dau-chart"
import { GaBody, GaCard, GaPlaceholder, KpiCards, RangeTabs } from "@/features/insights/ga-parts"
import { feedbackState, initials, isPendingFeedback, isSeen, isWaiting, resolutionName } from "@/lib/feedback"
import { ago, fmt, greeting, plural } from "@/lib/format"
import { issueFormat, issueStep, problemName } from "@/lib/imports"
import type { Feedback, ImportIssue } from "@/lib/types"
import { cn } from "@/lib/utils"

const clip = (s: string, n = 52) => (s.length > n ? `${s.slice(0, n).trimEnd()}…` : s)

/** Waiting for you, then new, then imports that read nothing. */
function useNeedsYou() {
  const { feedback, importIssues } = useAdmin()
  return React.useMemo(() => {
    const waiting = feedback.data.filter(isWaiting).sort((a, b) => (b.lastUserAt ?? 0) - (a.lastUserAt ?? 0))
    const fresh = feedback.data
      .filter((m) => !isWaiting(m) && !m.done && !isSeen(m))
      .sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0))
    const failed = importIssues.data
      .filter((m) => !m.done && m.problem !== "partial")
      .sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0))
    return { waiting, fresh, failed }
  }, [feedback.data, importIssues.data])
}

type Activity = { at: number; key: string; who: string; brand?: boolean; text: React.ReactNode; href: string }

/** Only what the data already holds: messages, replies both ways, import reports. */
function useActivity(): Activity[] {
  const { feedback, importIssues } = useAdmin()
  return React.useMemo(() => {
    const out: Activity[] = []
    for (const m of feedback.data) {
      const who = m.contact || "Someone"
      const q = <q className="text-muted-foreground">{clip(m.text)}</q>
      const href = conversationHref(m.id)
      if (m.createdAt)
        out.push({ at: m.createdAt, key: `${m.id}-c`, who: initials(m.contact), href, text: <><b>{who}</b> sent {m.kind === "idea" ? "an idea" : m.kind === "problem" ? "a problem" : "feedback"} {q}</> })
      if (m.lastUserAt && m.userCount)
        out.push({ at: m.lastUserAt, key: `${m.id}-u`, who: initials(m.contact), href, text: <><b>{who}</b> replied to {q}</> })
      if (m.lastTeamAt)
        out.push({
          at: m.lastTeamAt,
          key: `${m.id}-t`,
          who: "",
          brand: true,
          href,
          text: (
            <>
              <b>You</b> replied to {q}
              {m.done && m.resolution ? <Pill tone="green" className="ml-1.5 h-5 align-middle">{resolutionName[m.resolution]}</Pill> : null}
            </>
          ),
        })
    }
    for (const m of importIssues.data) {
      if (!m.createdAt) continue
      out.push({
        at: m.createdAt,
        key: `${m.id}-i`,
        who: "",
        href: `/imports/?id=${encodeURIComponent(m.id)}`,
        text: (
          <>
            <b>Import {(problemName[m.problem]?.label || m.problem).toLowerCase()}</b>: {issueFormat(m)} .{m.extension || "?"} while {issueStep(m)}
          </>
        ),
      })
    }
    return out.sort((a, b) => b.at - a.at).slice(0, 8)
  }, [feedback.data, importIssues.data])
}

function NeedsRow({ href, dot, icon, title, sub, at, bold }: { href: string; dot: "red" | "green" | "amber"; icon: React.ReactNode; title: string; sub: string; at: number | null; bold?: boolean }) {
  return (
    <Link href={href} className="flex items-center gap-3 border-t px-[18px] py-[11px] text-[13.5px] transition-colors hover:bg-accent/60">
      <Dot tone={dot} />
      {icon}
      <div className="min-w-0 flex-1">
        <div className={cn("truncate", bold && "font-bold")}>{title}</div>
        <div className="truncate text-xs text-muted-foreground">{sub}</div>
      </div>
      <span className="text-xs whitespace-nowrap text-muted-foreground">{ago(at)}</span>
      <ChevronRightIcon className="size-3.5 shrink-0 text-muted-foreground" />
    </Link>
  )
}

function NeedsYou() {
  const { feedback, importIssues, retry } = useAdmin()
  const { waiting, fresh, failed } = useNeedsYou()
  const rows: React.ReactNode[] = []
  const fbRow = (m: Feedback) => (
    <NeedsRow
      key={m.id}
      href={conversationHref(m.id)}
      dot={isWaiting(m) ? "red" : "green"}
      icon={<KindIcon kind={m.kind} />}
      title={m.text}
      bold={feedbackState(m) !== "seen"}
      sub={[isWaiting(m) ? "Replied to you" : "New", m.contact || "Anonymous", m.appVersion].filter(Boolean).join(" · ")}
      at={isWaiting(m) ? m.lastUserAt ?? null : m.createdAt}
    />
  )
  const imRow = (m: ImportIssue) => (
    <NeedsRow
      key={m.id}
      href={`/imports/?id=${encodeURIComponent(m.id)}`}
      dot="amber"
      icon={<KindIcon icon={FileWarningIcon} tone="red" />}
      title={`Import ${(problemName[m.problem]?.label || m.problem).toLowerCase()}: ${issueFormat(m)} .${m.extension || "?"} while ${issueStep(m)}`}
      bold
      sub={[`${fmt(m.rows)} rows, ${fmt(m.records)} read`, m.appVersion].filter(Boolean).join(" · ")}
      at={m.createdAt}
    />
  )
  const LIMIT = 6
  for (const m of waiting) rows.push(fbRow(m))
  for (const m of fresh) rows.push(fbRow(m))
  for (const m of failed) rows.push(imRow(m))
  const more = rows.length - LIMIT

  let body: React.ReactNode
  if (feedback.status === "loading" || importIssues.status === "loading")
    body = (
      <div className="divide-y border-t">
        {Array.from({ length: 4 }, (_, i) => (
          <div key={i} className="flex items-center gap-3 px-[18px] py-3.5">
            <Skeleton className="size-[26px] rounded-[7px]" />
            <div className="flex-1 space-y-1.5">
              <Skeleton className="h-3 w-3/4" />
              <Skeleton className="h-2.5 w-1/3" />
            </div>
          </div>
        ))}
      </div>
    )
  else if (feedback.status === "error") body = <ErrorState title="Couldn't load feedback" error={feedback.error!} onRetry={() => retry("feedback")} className="border-t py-10" />
  else if (!rows.length)
    body = (
      <EmptyState icon={CheckCheckIcon} tone="green" title="Nothing needs you" className="border-t py-10">
        No one is waiting for a reply, nothing is new, and no import has failed.
      </EmptyState>
    )
  else
    body = (
      <>
        {rows.slice(0, LIMIT)}
        {more > 0 && (
          <Link href="/feedback/" className="block border-t px-[18px] py-2.5 text-[13px] font-semibold text-muted-foreground hover:bg-accent/60 hover:text-foreground">
            and {more} more
          </Link>
        )}
      </>
    )

  return (
    <section className="min-w-0 overflow-hidden rounded-xl border bg-card shadow-sm">
      <div className="flex items-start gap-3 px-[18px] pt-4 pb-3">
        <div className="min-w-0 flex-1">
          <h2 className="text-base font-bold tracking-[-0.2px]">Needs you</h2>
          <p className="mt-0.5 text-[13.5px] text-muted-foreground">Waiting for a reply, then new, then failed imports</p>
        </div>
        <Button variant="ghost" size="xs" asChild>
          <Link href="/feedback/">
            Open inbox
            <ArrowRightIcon />
          </Link>
        </Button>
      </div>
      {body}
    </section>
  )
}

export function Overview() {
  const { feedback } = useAdmin()
  const ins = useInsightsAutoload()
  const activity = useActivity()
  const waiting = feedback.data.filter(isWaiting).length
  const pending = feedback.data.filter(isPendingFeedback).length
  const [now] = React.useState(() => new Date())
  const { view } = ins
  const dau = view.dau

  return (
    <PageFrame crumbs={[{ label: "Overview" }]}>
      <PageHeader
        title={greeting(now)}
        description={
          <>
            {now.toLocaleDateString(undefined, { weekday: "long", day: "numeric", month: "long" })}
            {feedback.status === "ready" &&
              (waiting
                ? ` · ${plural(waiting, "person is", "people are")} waiting for a reply`
                : pending
                  ? ` · ${plural(pending, "message", "messages")} pending`
                  : " · the inbox is clear")}
          </>
        }
      >
        <RangeTabs />
      </PageHeader>

      {!ins.connected && <GaCard compact />}
      <KpiCards />

      <div className="mt-3.5 grid gap-3.5 xl:grid-cols-[minmax(0,1.25fr)_minmax(0,1fr)]">
        <NeedsYou />
        <Panel
          title="Daily active users"
          description={dau.state === "ok" ? `${fmt(dau.value.cur[dau.value.cur.length - 1])} yesterday · last ${view.days} days` : `Last ${view.days} days`}
          action={
            <Button variant="ghost" size="xs" asChild>
              <Link href="/insights/">
                Insights
                <ArrowRightIcon />
              </Link>
            </Button>
          }
        >
          {dau.state === "loading" ? (
            <Skeleton className="h-[238px] w-full rounded-[10px]" />
          ) : dau.state === "off" ? (
            <GaPlaceholder height={238}>Connect Google Analytics to see daily active users.</GaPlaceholder>
          ) : (
            <GaBody panel={dau}>{(d) => <DauChart data={d} height={238} labelEvery={view.days <= 7 ? 1 : view.days <= 30 ? 7 : 30} />}</GaBody>
          )}
        </Panel>
      </div>

      <Panel className="mt-3.5" title="Recent activity" bodyClassName="pt-1">
        {feedback.status === "loading" ? (
          <div className="space-y-3 py-2">
            <Skeleton className="h-3.5 w-2/3" />
            <Skeleton className="h-3.5 w-1/2" />
          </div>
        ) : !activity.length ? (
          <p className="py-2 text-[13.5px] text-muted-foreground">Nothing yet. Messages, replies and import reports appear here.</p>
        ) : (
          <div>
            {activity.map((a) => (
              <Link key={a.key} href={a.href} className="-mx-2 flex items-start gap-3 rounded-lg px-2 py-2.5 text-[13.5px] hover:bg-accent/60">
                <Avatar size="sm" brand={a.brand} text={a.brand ? "AD" : a.who} className="mt-px" />
                <div className="min-w-0 flex-1 [&_q]:before:content-['“'] [&_q]:after:content-['”']">{a.text}</div>
                <span className="text-xs whitespace-nowrap text-muted-foreground">{ago(a.at)}</span>
              </Link>
            ))}
          </div>
        )}
      </Panel>
    </PageFrame>
  )
}

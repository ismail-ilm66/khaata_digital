"use client"

import * as React from "react"
import {
  ChartLineIcon,
  DownloadIcon,
  InboxIcon,
  Loader2Icon,
  RefreshCwIcon,
  ShieldCheckIcon,
  TrendingDownIcon,
  TrendingUpIcon,
  TriangleAlertIcon,
  UsersIcon,
  type LucideIcon,
} from "lucide-react"

import { GoogleMark } from "@/components/admin/auth-screens"
import { Dot, Sparkline } from "@/components/admin/bits"
import { useAdmin } from "@/components/admin/admin-provider"
import { useInsights } from "@/components/admin/insights-provider"
import { Button } from "@/components/ui/button"
import { Skeleton } from "@/components/ui/skeleton"
import { fmt } from "@/lib/format"
import { DATA_API, GA_PROPERTY } from "@/lib/ga-config"
import type { GaError } from "@/lib/ga"
import { RANGES, type Change, type Panel, type Range } from "@/lib/insights"
import { cn } from "@/lib/utils"
import { Segmented } from "@/components/admin/list-controls"

export function RangeTabs() {
  const { days, setDays } = useInsights()
  return <Segmented<Range> value={days} onChange={setDays} options={RANGES.map((d) => ({ value: d, label: `${d} days` }))} />
}

/** Why GA4 isn't showing, and the one thing to do about it (today's gaCard). */
export function GaCard({ compact }: { compact?: boolean }) {
  const { connected, ended, error, connect, connecting, note, refresh } = useInsights()
  const connectButton = (label: string) => (
    <Button onClick={connect} disabled={connecting} className="shrink-0">
      {connecting ? <Loader2Icon className="animate-spin" /> : <GoogleMark />}
      {connecting ? "Waiting for Google…" : label}
    </Button>
  )
  const retry = (
    <Button variant="outline" onClick={refresh}>
      <RefreshCwIcon />
      Try again
    </Button>
  )

  let title: React.ReactNode
  let text: React.ReactNode
  let actions: React.ReactNode
  let bad = false
  if (!connected) {
    title = ended ? "The Google Analytics connection ended" : "Connect Google Analytics"
    text = (
      <>
        {ended
          ? "It lasts about an hour. Connect again to see usage, installs, versions and crashes."
          : `Usage, installs, versions and crashes come from GA4 (property ${GA_PROPERTY}). Google asks once to let this page read Analytics: read-only, for about an hour.`}
        {!compact && " The first time, Google may warn that the app isn't verified: it's ours, so choose Advanced, then continue."}
      </>
    )
    actions = connectButton(ended ? "Reconnect" : "Connect")
  } else if (error) {
    bad = true
    const e = error
    if (e.kind === "disabled") {
      title = "The Google Analytics Data API is off"
      text = "Turn it on for the Firebase project's Google Cloud project (kharcha-app-82fd3), wait a minute, then try again."
      actions = (
        <>
          <Button asChild>
            <a href={e.activation || DATA_API} target="_blank" rel="noopener">
              Enable the API
            </a>
          </Button>
          {retry}
        </>
      )
    } else if (e.kind === "denied") {
      title = `This account can't read GA4 property ${GA_PROPERTY}`
      text = "In Google Analytics → Admin → Property access management, add this account with the Viewer role, then try again."
      actions = retry
    } else if (e.kind === "scope") {
      title = "Google didn't give Analytics access"
      text = 'Connect again and leave "See and download your Google Analytics data" ticked.'
      actions = connectButton("Connect again")
    } else if (e.kind === "quota") {
      title = "Google Analytics' hourly limit is used up"
      text = "GA4 limits how many reports a property can run each hour. Try again later."
      actions = retry
    } else {
      title = "Couldn't load Google Analytics"
      text = e.message
      actions = retry
    }
  } else return null

  return (
    <div className={cn("mb-3.5 flex flex-wrap items-start gap-4 rounded-xl border bg-card px-5 py-[18px] shadow-sm", bad && "border-destructive/50 shadow-[inset_3px_0_0_var(--destructive)]")}>
      <div className={cn("grid size-9 shrink-0 place-items-center rounded-[10px]", bad ? "bg-destructive-soft text-destructive" : "bg-primary-soft text-primary")}>
        {bad ? <TriangleAlertIcon className="size-4" /> : <ChartLineIcon className="size-4" />}
      </div>
      <div className="min-w-0 flex-1 basis-72">
        <h2 className="text-base font-bold tracking-[-0.2px]">{title}</h2>
        <p className="mt-0.5 max-w-[640px] text-[13.5px] text-muted-foreground">{text}</p>
        {note && <p className="mt-2 text-[13px] text-destructive">{note}</p>}
      </div>
      <div className="flex flex-wrap gap-2">{actions}</div>
    </div>
  )
}

/** The body of a GA4 panel: the report, or why there isn't one. */
export function GaBody<T>({ panel, children, rows = 4 }: { panel: Panel<T>; children: (v: T) => React.ReactNode; rows?: number }) {
  if (panel.state === "off") return <GaPlaceholder>Connect Google Analytics to see this.</GaPlaceholder>
  if (panel.state === "unavailable") return <GaPlaceholder>Google Analytics didn&apos;t answer; see above.</GaPlaceholder>
  if (panel.state === "loading") return <BarsSkeleton rows={rows} />
  if (panel.state === "error") return <PanelError error={panel.error} />
  return <>{children(panel.value)}</>
}

export function GaPlaceholder({ children, height }: { children: React.ReactNode; height?: number }) {
  return (
    <div className="grid place-items-center rounded-[10px] border border-dashed px-4 py-8 text-center text-[13px] text-muted-foreground" style={{ height }}>
      {children}
    </div>
  )
}

export function BarsSkeleton({ rows = 4 }: { rows?: number }) {
  return (
    <div className="grid gap-3" aria-busy="true">
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="grid grid-cols-[120px_1fr_44px] items-center gap-3">
          <Skeleton className="h-3 w-20" />
          <Skeleton className="h-2" style={{ width: `${85 - i * 15}%` }} />
          <Skeleton className="ml-auto h-3 w-8" />
        </div>
      ))}
    </div>
  )
}

export function PanelError({ error }: { error: GaError }) {
  return (
    <div className="flex gap-2.5 rounded-[10px] bg-warning-soft px-3 py-2.5 text-[13px]">
      <TriangleAlertIcon className="mt-0.5 size-4 shrink-0 text-warning" />
      {error.kind === "dimension" ? (
        <span>
          GA4 doesn&apos;t know the <code className="font-mono text-[12.5px]">{error.param}</code> parameter yet. Register it: Google Analytics → Admin →
          Custom definitions → Create custom dimension, scope <b>Event</b>, event parameter <code className="font-mono text-[12.5px]">{error.param}</code>.
          Numbers start from the day it&apos;s registered.
        </span>
      ) : (
        <span>Couldn&apos;t load this: {error.message}</span>
      )}
    </div>
  )
}

// ── KPI cards ──

function ChangeLine({ c, long, days }: { c: Change; long?: boolean; days: number }) {
  const Icon = c.dir === "up" ? TrendingUpIcon : c.dir === "down" ? TrendingDownIcon : null
  return (
    <div title={c.title} className={cn("flex items-center gap-1 text-[12.5px] font-semibold text-muted-foreground", c.dir === "up" && "text-primary", c.dir === "down" && "text-destructive")}>
      {Icon && <Icon className="size-3.5 shrink-0" />}
      <span className="truncate">
        {c.text}
        {long && c.dir !== "none" && <span className="max-xl:hidden"> vs previous {days} days</span>}
      </span>
    </div>
  )
}

function Kpi({ label, icon: Icon, value, spark, foot, muted }: { label: string; icon: LucideIcon; value: React.ReactNode; spark?: number[]; foot: React.ReactNode; muted?: boolean }) {
  return (
    <div className="min-w-0 rounded-xl border bg-card px-[18px] py-4 shadow-sm">
      <div className="flex items-center gap-1.5 text-[13px] font-semibold text-muted-foreground">
        <Icon className="size-3.5" />
        {label}
      </div>
      <div className="mt-1.5 flex items-end justify-between gap-2">
        <div className={cn("text-[28px] leading-tight font-bold tracking-[-0.8px] tabular", muted && "text-muted-foreground")}>{value}</div>
        {spark && <Sparkline values={spark} className="mb-1.5 max-sm:hidden" />}
      </div>
      <div className="mt-0.5 min-h-[19px]">{foot}</div>
    </div>
  )
}

/** Active users, new installs, crash-free users (GA4) and open feedback (Firestore). */
export function KpiCards() {
  const { view } = useInsights()
  const { feedback } = useAdmin()
  const fbLoading = feedback.status === "loading"
  const { kpis, days, dau } = view
  const dauValue = dau.state === "ok" ? dau.value : null
  const gaFoot = kpis.state === "off" ? "Needs Google Analytics" : kpis.state === "error" ? "Couldn't load" : null
  const gaValue = (v: React.ReactNode) => (kpis.state === "loading" ? <Skeleton className="my-2 h-7 w-20" /> : kpis.state === "ok" ? v : "–")
  const muted = kpis.state === "off" || kpis.state === "error"
  const footOr = (n: React.ReactNode) => (kpis.state === "loading" ? <Skeleton className="h-3 w-28" /> : gaFoot ? <span className="text-[12.5px] font-semibold text-muted-foreground">{gaFoot}</span> : n)
  const c = kpis.crash
  const f = kpis.feedback
  return (
    <div className="grid grid-cols-2 gap-3.5 xl:grid-cols-4 max-sm:gap-2.5">
      <Kpi
        label="Active users"
        icon={UsersIcon}
        muted={muted}
        value={gaValue(fmt(kpis.active.value))}
        spark={kpis.state === "ok" ? dauValue?.cur : undefined}
        foot={footOr(<ChangeLine c={kpis.active.change} long days={days} />)}
      />
      <Kpi
        label="New installs"
        icon={DownloadIcon}
        muted={muted}
        value={gaValue(fmt(kpis.installs.value))}
        spark={kpis.state === "ok" ? dauValue?.installs : undefined}
        foot={footOr(<ChangeLine c={kpis.installs.change} days={days} />)}
      />
      <Kpi
        label="Crash-free users"
        icon={ShieldCheckIcon}
        muted={muted || (kpis.state === "ok" && !c)}
        value={gaValue(c ? `${(c.rate * 100).toFixed(1)}%` : "–")}
        foot={footOr(
          !c ? (
            <span className="text-[12.5px] font-semibold text-muted-foreground">No crash data</span>
          ) : c.pts === null ? (
            <span className="text-[12.5px] font-semibold text-muted-foreground">{fmt(c.affected)} had a crash</span>
          ) : (
            <div
              title={`${fmt(c.affected)} users had a crash`}
              className={cn(
                "flex items-center gap-1 text-[12.5px] font-semibold text-muted-foreground",
                Math.abs(c.pts) >= 0.05 && (c.pts > 0 ? "text-primary" : "text-destructive"),
              )}
            >
              {Math.abs(c.pts) < 0.05 ? null : c.pts > 0 ? <TrendingUpIcon className="size-3.5" /> : <TrendingDownIcon className="size-3.5" />}
              <span className="truncate">
                {Math.abs(c.pts) < 0.05 ? "steady" : `${Math.abs(c.pts).toFixed(1)} pts`} · {fmt(c.affected)} had a crash
              </span>
            </div>
          ),
        )}
      />
      <Kpi
        label="Open feedback"
        icon={InboxIcon}
        value={fbLoading ? <Skeleton className="my-2 h-7 w-12" /> : fmt(f.open)}
        foot={
          fbLoading ? (
            <Skeleton className="h-3 w-28" />
          ) : (
          <div className="flex items-center gap-1.5 truncate text-[12.5px] font-semibold text-muted-foreground" title={f.title}>
            {f.waiting > 0 && (
              <>
                <Dot tone="red" className="size-1.5 ring-0" />
                <span className="text-destructive">{f.waiting} waiting for you</span>·
              </>
            )}
            <span className="truncate">
              {fmt(f.newCur)} new · {fmt(f.total)} in all
            </span>
          </div>
          )
        }
      />
    </div>
  )
}

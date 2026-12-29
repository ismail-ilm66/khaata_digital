"use client"

// Small shared pieces: kind and status marks, avatars, page headers,
// empty / error blocks, bars and sparklines. One place, used everywhere.

import * as React from "react"
import {
  BugIcon,
  CheckCheckIcon,
  CloudOffIcon,
  LightbulbIcon,
  MessageCircleIcon,
  RotateCwIcon,
  UserRoundIcon,
  type LucideIcon,
} from "lucide-react"

import { Button } from "@/components/ui/button"
import { Skeleton } from "@/components/ui/skeleton"
import { feedbackState, kindName, resolutionName, type FeedbackState } from "@/lib/feedback"
import type { Bar } from "@/lib/insights"
import { errorText, type AdminError, type Feedback } from "@/lib/types"
import { cn } from "@/lib/utils"

// ── Tones ──

export type Tone = "green" | "red" | "amber" | "blue" | "soft"

const toneClass: Record<Tone, string> = {
  green: "bg-primary-soft text-primary",
  red: "bg-destructive-soft text-destructive",
  amber: "bg-warning-soft text-warning",
  blue: "bg-info-soft text-info",
  soft: "bg-muted text-muted-foreground",
}

export function Pill({ tone = "soft", className, children, ...props }: React.ComponentProps<"span"> & { tone?: Tone }) {
  return (
    <span
      className={cn(
        "inline-flex h-[22px] shrink-0 items-center gap-1.5 rounded-md px-2 text-xs font-semibold whitespace-nowrap [&_svg]:size-3.5",
        toneClass[tone],
        className,
      )}
      {...props}
    >
      {children}
    </span>
  )
}

export function Count({ value, hot, className }: { value: React.ReactNode; hot?: boolean; className?: string }) {
  return (
    <span
      className={cn(
        "inline-flex h-5 min-w-5 items-center justify-center rounded-full px-1.5 text-[11.5px] font-bold tabular",
        hot ? "bg-primary text-primary-foreground" : "bg-muted text-muted-foreground",
        className,
      )}
    >
      {value}
    </span>
  )
}

export function Dot({ tone, className }: { tone: "red" | "green" | "amber" | "grey" | "hollow"; className?: string }) {
  return (
    <span
      aria-hidden
      className={cn(
        "inline-block size-2 shrink-0 rounded-full",
        tone === "red" && "bg-destructive ring-3 ring-destructive-soft",
        tone === "green" && "bg-primary",
        tone === "amber" && "bg-warning",
        tone === "grey" && "bg-chart-grey",
        tone === "hollow" && "border-[1.5px] border-muted-foreground bg-transparent",
        className,
      )}
    />
  )
}

// ── Feedback kind and state ──

const kindMeta: Record<string, { icon: LucideIcon; tone: Tone }> = {
  idea: { icon: LightbulbIcon, tone: "amber" },
  problem: { icon: BugIcon, tone: "red" },
  other: { icon: MessageCircleIcon, tone: "soft" },
}

export function KindBadge({ kind, className }: { kind: string; className?: string }) {
  const meta = kindMeta[kind] || kindMeta.other
  const Icon = meta.icon
  return (
    <Pill tone={meta.tone} className={className}>
      <Icon />
      {kindName[kind] || "Other"}
    </Pill>
  )
}

export function KindIcon({ kind, icon, tone, className }: { kind?: string; icon?: LucideIcon; tone?: Tone; className?: string }) {
  const meta = kindMeta[kind || "other"] || kindMeta.other
  const Icon = icon || meta.icon
  return (
    <span
      title={kind ? kindName[kind] : undefined}
      className={cn("grid size-[26px] shrink-0 place-items-center rounded-[7px] [&_svg]:size-3.5", toneClass[tone || meta.tone], className)}
    >
      <Icon />
    </span>
  )
}

const stateMeta: Record<FeedbackState, { label: string; dot: "red" | "green" | "hollow" | "grey" }> = {
  waiting: { label: "Waiting for you", dot: "red" },
  new: { label: "New", dot: "green" },
  seen: { label: "Seen", dot: "hollow" },
  replied: { label: "Replied", dot: "grey" },
  done: { label: "Done", dot: "grey" },
}

export function StatusLabel({ m, className }: { m: Feedback; className?: string }) {
  const s = feedbackState(m)
  const meta = stateMeta[s]
  return (
    <span className={cn("inline-flex items-center gap-[7px] whitespace-nowrap", className)}>
      <Dot tone={meta.dot} />
      {s === "done" ? `Done · ${resolutionName[m.resolution || ""] || "Done"}` : meta.label}
    </span>
  )
}

// ── People ──

export function Avatar({ text, brand, size = "md", className }: { text?: string; brand?: boolean; size?: "sm" | "md"; className?: string }) {
  return (
    <span
      className={cn(
        "inline-grid shrink-0 place-items-center rounded-full font-bold leading-none",
        size === "sm" ? "size-6 text-[11px]" : "size-8 text-[12.5px]",
        brand ? "bg-primary-soft text-primary" : "bg-muted text-muted-foreground",
        className,
      )}
    >
      {text || <UserRoundIcon className="size-3.5" />}
    </span>
  )
}

export function Logo({ className }: { className?: string }) {
  return (
    <div
      className={cn(
        "grid size-7 shrink-0 place-items-center rounded-lg bg-primary text-[15px] font-extrabold text-primary-foreground",
        className,
      )}
    >
      K
    </div>
  )
}

// ── Page structure ──

export function PageHeader({ title, description, children }: { title: React.ReactNode; description?: React.ReactNode; children?: React.ReactNode }) {
  return (
    <div className="mb-5 flex flex-wrap items-end gap-x-4 gap-y-3">
      <div className="min-w-0 flex-1 basis-64">
        <h1 className="text-[22px] leading-tight font-bold tracking-[-0.4px]">{title}</h1>
        {description && <p className="mt-0.5 text-[13.5px] text-muted-foreground">{description}</p>}
      </div>
      {children && <div className="flex flex-wrap items-center gap-2">{children}</div>}
    </div>
  )
}

export function Panel({
  title,
  description,
  action,
  children,
  className,
  bodyClassName,
}: {
  title: React.ReactNode
  description?: React.ReactNode
  action?: React.ReactNode
  children: React.ReactNode
  className?: string
  bodyClassName?: string
}) {
  return (
    <section className={cn("min-w-0 rounded-xl border bg-card shadow-sm", className)}>
      <div className="flex items-start gap-3 px-[18px] pt-4">
        <div className="min-w-0 flex-1">
          <h2 className="text-base font-bold tracking-[-0.2px]">{title}</h2>
          {description && <p className="mt-0.5 text-[13.5px] text-muted-foreground">{description}</p>}
        </div>
        {action}
      </div>
      <div className={cn("px-[18px] pt-3.5 pb-[18px]", bodyClassName)}>{children}</div>
    </section>
  )
}

// ── States ──

export function EmptyState({
  icon: Icon = CheckCheckIcon,
  tone = "soft",
  title,
  children,
  action,
  className,
}: {
  icon?: LucideIcon
  tone?: "soft" | "green" | "red"
  title: string
  children?: React.ReactNode
  action?: React.ReactNode
  className?: string
}) {
  return (
    <div className={cn("grid justify-items-center gap-1.5 px-6 py-14 text-center", className)}>
      <div className={cn("mb-1.5 grid size-11 place-items-center rounded-xl [&_svg]:size-5", toneClass[tone])}>
        <Icon />
      </div>
      <h3 className="text-[15.5px] font-bold">{title}</h3>
      {children && <div className="mb-2.5 max-w-[380px] text-[13.5px] text-muted-foreground">{children}</div>}
      {action && <div className="flex flex-wrap justify-center gap-2">{action}</div>}
    </div>
  )
}

export function ErrorState({ title, error, onRetry, className }: { title: string; error: AdminError; onRetry?: () => void; className?: string }) {
  const offline = error.code === "unavailable"
  return (
    <EmptyState icon={CloudOffIcon} tone="red" title={title} className={className}>
      <p>
        {error.code === "permission-denied"
          ? "Firestore refused: this account isn't allowed to read it."
          : offline
            ? "Firestore didn't answer. Check the connection; this retries by itself when you're back online."
            : "Something went wrong reading Firestore."}
      </p>
      <code className="mt-2 inline-block rounded-md bg-muted px-1.5 py-0.5 font-mono text-xs text-muted-foreground">
        {error.code ? `${errorText(error)} · ` : ""}
        {error.message}
      </code>
      {onRetry && (
        <div className="mt-3.5 flex justify-center">
          <Button size="sm" onClick={onRetry}>
            <RotateCwIcon />
            Retry
          </Button>
        </div>
      )}
    </EmptyState>
  )
}

export function SkeletonRows({ rows = 6, className }: { rows?: number; className?: string }) {
  const widths = [80, 62, 90, 55, 72, 85, 60, 70]
  return (
    <div className={cn("divide-y", className)} aria-busy="true" aria-label="Loading">
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="flex h-[58px] items-center gap-3 px-4">
          <Skeleton className="h-3 w-24" />
          <Skeleton className="size-[26px] rounded-[7px]" />
          <Skeleton className="h-3" style={{ width: `${widths[i % widths.length] / 2}%` }} />
          <span className="flex-1" />
          <Skeleton className="h-3 w-12" />
        </div>
      ))}
    </div>
  )
}

// ── Charts ──

export function Bars({ items }: { items: Bar[] }) {
  return (
    <div className="grid gap-2.5">
      {items.map((it) => (
        <div
          key={it.label}
          title={it.title}
          className="grid grid-cols-[minmax(0,120px)_minmax(0,1fr)_44px] items-center gap-3 text-[13px]"
        >
          <span className="truncate">{it.label}</span>
          <div className="h-2 overflow-hidden rounded bg-muted">
            <div
              className={cn("h-full rounded", it.grey ? "bg-chart-grey" : "bg-chart-1", it.fill > 0 && "min-w-[3px]")}
              style={{ width: `${(Math.min(1, it.fill) * 100).toFixed(1)}%` }}
            />
          </div>
          <span className="text-right font-bold tabular">{it.value}</span>
        </div>
      ))}
    </div>
  )
}

export function Sparkline({ values, width = 96, height = 32, className }: { values: number[]; width?: number; height?: number; className?: string }) {
  if (values.length < 2) return null
  const max = Math.max(...values)
  const min = Math.min(...values)
  const x = (i: number) => (i * width) / (values.length - 1)
  const y = (v: number) => height - 2 - ((v - min) / (max - min || 1)) * (height - 4)
  const d = values.map((v, i) => `${i ? "L" : "M"}${x(i).toFixed(1)},${y(v).toFixed(1)}`).join("")
  return (
    <svg width={width} height={height} className={cn("block shrink-0", className)} aria-hidden>
      <path d={d} fill="none" stroke="var(--chart-1)" strokeWidth={1.75} strokeLinejoin="round" strokeLinecap="round" />
    </svg>
  )
}

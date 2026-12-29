"use client"

import * as React from "react"
import { Area, CartesianGrid, ComposedChart, Line, ReferenceDot, XAxis, YAxis } from "recharts"

import { ChartContainer, ChartTooltip, type ChartConfig } from "@/components/ui/chart"
import { compact, dayLabelShort, fmt } from "@/lib/format"
import { cn } from "@/lib/utils"

export interface DauData {
  cur: number[]
  prev: number[]
  dates: Date[]
  prevDates: Date[]
}

interface Point {
  i: number
  cur: number
  prev: number
  date: Date
  prevDate: Date
}

const config = {
  cur: { label: "Active users", color: "var(--chart-1)" },
  prev: { label: "Period before", color: "var(--chart-2)" },
} satisfies ChartConfig

function niceStep(max: number) {
  const raw = Math.max(1, max / 4)
  const p = 10 ** Math.floor(Math.log10(raw))
  return ([1, 2, 5, 10].find((m) => m * p >= raw) ?? 10) * p
}

function DauTooltip({ active, payload }: { active?: boolean; payload?: readonly { payload?: unknown }[] }) {
  const p = payload?.[0]?.payload as Point | undefined
  if (!active || !p) return null
  return (
    <div className="rounded-[10px] border bg-card px-2.5 py-2 text-[12.5px] whitespace-nowrap shadow-lg">
      <div className="font-bold">{p.date.toLocaleDateString(undefined, { weekday: "short", day: "numeric", month: "short" })}</div>
      <div className="mt-1 flex items-center gap-1.5">
        <span className="size-2 rounded-full bg-chart-1" />
        <span className="flex-1">Active users</span>
        <b className="ml-3.5 tabular">{fmt(p.cur)}</b>
      </div>
      <div className="flex items-center gap-1.5 text-muted-foreground">
        <span className="size-2 rounded-full bg-chart-2" />
        <span className="flex-1">Period before · {dayLabelShort(p.prevDate)}</span>
        <b className="ml-3.5 tabular">{fmt(p.prev)}</b>
      </div>
    </div>
  )
}

/** Daily active users, the period before dashed; hover for both days. */
export function DauChart({ data, height = 220, labelEvery, className }: { data: DauData; height?: number; labelEvery?: number; className?: string }) {
  const n = data.cur.length
  const points: Point[] = data.cur.map((v, i) => ({ i, cur: v, prev: data.prev[i] ?? 0, date: data.dates[i], prevDate: data.prevDates[i] }))
  const max = Math.max(1, ...data.cur, ...data.prev)
  // Headroom over the highest day, so the last day's label fits above it.
  const step = niceStep(max)
  const top = Math.ceil((max * 1.12) / step) * step
  const yTicks: number[] = []
  for (let v = 0; v <= top; v += step) yTicks.push(v)
  // Evenly spaced dates, counted back from the last day so it's always shown.
  const every = labelEvery ?? (n <= 7 ? 1 : n <= 30 ? 5 : 15)
  const xTicks: number[] = []
  for (let i = n - 1; i >= 0; i -= every) xTicks.unshift(i)
  const last = n - 1

  return (
    <ChartContainer config={config} className={cn("aspect-auto w-full", className)} style={{ height }}>
      <ComposedChart data={points} margin={{ top: 20, right: 8, bottom: 0, left: 0 }}>
        <defs>
          <linearGradient id="dauFill" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="var(--chart-1)" stopOpacity={0.14} />
            <stop offset="100%" stopColor="var(--chart-1)" stopOpacity={0.03} />
          </linearGradient>
        </defs>
        <CartesianGrid vertical={false} stroke="var(--border)" />
        <XAxis
          dataKey="i"
          type="number"
          domain={[0, last]}
          ticks={xTicks}
          tick={(t: { x: string | number; y: string | number; payload: { value: number } }) => (
            // The last date ends at the edge and the first starts there, so neither is cut off.
            <text
              x={Number(t.x)}
              y={Number(t.y) + 10}
              textAnchor={t.payload.value === last ? "end" : t.payload.value === 0 && n > 1 ? "start" : "middle"}
              fill="var(--muted-foreground)"
              fontSize={11}
            >
              {data.dates[t.payload.value] ? dayLabelShort(data.dates[t.payload.value]) : ""}
            </text>
          )}
          tickLine={false}
          axisLine={false}
          tickMargin={8}
          interval={0}
          padding={{ left: 4, right: 4 }}
        />
        <YAxis
          domain={[0, top]}
          ticks={yTicks}
          tickFormatter={(v: number) => compact(v)}
          tickLine={false}
          axisLine={false}
          width={38}
          tickMargin={6}
        />
        <ChartTooltip cursor={{ stroke: "var(--muted-foreground)", strokeDasharray: "2 3" }} content={(p) => <DauTooltip active={p.active} payload={p.payload} />} />
        <Area dataKey="cur" type="linear" fill="url(#dauFill)" stroke="none" isAnimationActive={false} activeDot={false} />
        <Line
          dataKey="prev"
          type="linear"
          stroke="var(--chart-2)"
          strokeWidth={1.5}
          strokeDasharray="4 4"
          dot={false}
          isAnimationActive={false}
          activeDot={{ r: 3.5, fill: "var(--chart-2)", stroke: "var(--card)", strokeWidth: 2 }}
        />
        <Line
          dataKey="cur"
          type="linear"
          stroke="var(--chart-1)"
          strokeWidth={2}
          dot={false}
          isAnimationActive={false}
          activeDot={{ r: 4, fill: "var(--chart-1)", stroke: "var(--card)", strokeWidth: 2 }}
        />
        {n > 0 && (
          <ReferenceDot
            x={last}
            y={data.cur[last]}
            r={4}
            fill="var(--chart-1)"
            stroke="var(--card)"
            strokeWidth={2}
            label={{ value: fmt(data.cur[last]), position: "top", offset: 9, fill: "var(--foreground)", fontSize: 12, fontWeight: 700 }}
          />
        )}
      </ComposedChart>
    </ChartContainer>
  )
}

export function DauLegend() {
  return (
    <div className="flex gap-4 text-[12.5px] whitespace-nowrap text-muted-foreground">
      <span className="flex items-center gap-1.5">
        <i className="inline-block w-3.5 border-t-2 border-chart-1" />
        This period
      </span>
      <span className="flex items-center gap-1.5">
        <i className="inline-block w-3.5 border-t-2 border-dashed border-chart-2" />
        Period before
      </span>
    </div>
  )
}

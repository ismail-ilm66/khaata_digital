"use client"

import Link from "next/link"
import { ArrowRightIcon, ArrowUpRightIcon, RefreshCwIcon } from "lucide-react"

import { Bars, PageHeader, Panel } from "@/components/admin/bits"
import { useInsightsAutoload } from "@/components/admin/insights-provider"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { Skeleton } from "@/components/ui/skeleton"
import { fmt, plural } from "@/lib/format"
import { CRASHLYTICS } from "@/lib/ga-config"
import { cn } from "@/lib/utils"
import { DauChart, DauLegend } from "./dau-chart"
import { BarsSkeleton, GaBody, GaCard, GaPlaceholder, KpiCards, PanelError, RangeTabs } from "./ga-parts"

export function Insights() {
  const ins = useInsightsAutoload()
  const { view, connected, loading, error, refresh } = ins
  const { days } = view

  return (
    <PageFrame crumbs={[{ label: "Insights" }]}>
      <PageHeader title="Insights" description="Usage from Google Analytics; feedback and imports from Firestore. Whole days, to yesterday.">
        <span className="flex items-center gap-1.5 text-[12.5px] text-muted-foreground">
          <RefreshCwIcon className={cn("size-3.5", loading && "animate-spin")} />
          {view.fresh} · Firestore live
        </span>
        <RangeTabs />
        {connected && !loading && !error && (
          <Button variant="outline" size="sm" onClick={refresh}>
            <RefreshCwIcon />
            Refresh
          </Button>
        )}
      </PageHeader>

      <GaCard />
      <KpiCards />

      <Panel className="mt-3.5" title="Daily active users" description={`Last ${days} days, to yesterday, against the ${days} days before`} action={<DauLegend />}>
        {view.dau.state === "loading" ? (
          <Skeleton className="h-[220px] w-full rounded-[10px]" />
        ) : view.dau.state === "off" ? (
          <GaPlaceholder height={200}>Connect Google Analytics to see this.</GaPlaceholder>
        ) : (
          <GaBody panel={view.dau}>{(d) => <DauChart data={d} />}</GaBody>
        )}
      </Panel>

      <div className="mt-3.5 grid gap-3.5 lg:grid-cols-2">
        <Panel title="Versions in use" description="Share of active users, last 7 days">
          <GaBody panel={view.versions} rows={5}>
            {(v) =>
              !v ? (
                <p className="text-[13.5px] text-muted-foreground">No one in the last 7 days.</p>
              ) : (
                <>
                  <Bars items={v.bars} />
                  <p className="mt-3 text-xs text-muted-foreground">Green is the latest release, {v.latest}. Someone who updated counts in both.</p>
                </>
              )
            }
          </GaBody>
        </Panel>

        <Panel
          title="How entries are added"
          description={
            view.entries.state === "ok"
              ? `${plural(view.entries.value.total, "entry", "entries")}${view.entries.value.calc !== null ? ` · calculator opened ${plural(view.entries.value.calc, "time", "times")}` : ""}`
              : `entry_added by way in, last ${days} days`
          }
        >
          <GaBody panel={view.entries}>
            {(e) =>
              !e.total ? (
                <p className="text-[13.5px] text-muted-foreground">No entries added in the last {days} days.</p>
              ) : (
                <>
                  <Bars items={e.bars} />
                  <p className="mt-3 text-xs text-muted-foreground">Add screen: the + button, a quick action or a shortcut.</p>
                </>
              )
            }
          </GaBody>
        </Panel>

        <Panel
          title="Imports"
          description={view.imports.sub}
          action={
            view.imports.ga ? (
              <span className="rounded-md bg-muted px-2 py-0.5 text-xs font-semibold whitespace-nowrap text-muted-foreground">
                {fmt(view.imports.ga.ok)} imported · {plural(view.imports.ga.bad, "problem", "problems")}
              </span>
            ) : undefined
          }
        >
          {view.imports.note?.kind === "error" && (
            <div className="mb-3">
              <PanelError error={view.imports.note.error} />
            </div>
          )}
          {view.imports.note?.kind === "loading" && (
            <div className="mb-4">
              <BarsSkeleton rows={2} />
            </div>
          )}
          {view.imports.ga &&
            (view.imports.ga.bars.length ? (
              <>
                <Bars items={view.imports.ga.bars} />
                <p className="mt-3 text-xs text-muted-foreground">The bar is the share imported. A file with skipped rows counts in both.</p>
              </>
            ) : (
              <p className="text-[13.5px] text-muted-foreground">No imports or problems in the last {days} days.</p>
            ))}
          {view.imports.ga && <hr className="my-4 border-border" />}
          <div className="mb-2.5 flex items-center gap-2 text-[13px]">
            <span className="flex-1 font-semibold text-muted-foreground">Problems reported in the app, by format</span>
            <Button variant="ghost" size="xs" asChild>
              <Link href="/imports/">
                Import issues
                <ArrowRightIcon />
              </Link>
            </Button>
          </div>
          {view.imports.problems.count ? (
            <>
              <Bars items={view.imports.problems.byFormat} />
              {view.imports.mode === "problems" && (
                <>
                  <div className="label-up mt-4 mb-2.5">By app version</div>
                  <Bars items={view.imports.problems.byVersion} />
                </>
              )}
            </>
          ) : (
            <p className="text-[13.5px] text-muted-foreground">No problems reported in the last {days} days.</p>
          )}
        </Panel>

        <Panel
          title="Crashes"
          description={`Users who had a crash, by version, last ${days} days`}
          action={
            <Button variant="ghost" size="xs" asChild>
              <a href={CRASHLYTICS} target="_blank" rel="noopener">
                Crashlytics
                <ArrowUpRightIcon />
              </a>
            </Button>
          }
          bodyClassName="pt-1.5"
        >
          <GaBody panel={view.crashes} rows={4}>
            {(list) =>
              !list.length ? (
                <p className="pt-2 text-[13.5px] text-muted-foreground">No crash data in GA4 for the last {days} days.</p>
              ) : (
                <table className="w-full text-[13px]">
                  <thead>
                    <tr className="[&>th]:h-[38px] [&>th]:border-b [&>th]:text-[12.5px] [&>th]:font-semibold [&>th]:text-muted-foreground">
                      <th className="text-left">Version</th>
                      <th className="text-right">Users</th>
                      <th className="text-right">Crashed</th>
                      <th className="text-right">Crash-free</th>
                    </tr>
                  </thead>
                  <tbody>
                    {list.map((r) => (
                      <tr
                        key={r.version}
                        title={`${r.version}: ${fmt(r.crashed)} of ${fmt(r.users)} users had a crash`}
                        className="[&>td]:h-[38px] [&>td]:border-b [&:last-child>td]:border-b-0"
                      >
                        <td className="font-mono text-[12.5px]">{r.version}</td>
                        <td className="text-right tabular">{fmt(r.users)}</td>
                        <td className="text-right tabular">{fmt(r.crashed)}</td>
                        <td className="text-right font-bold tabular">{(r.rate * 100).toFixed(1)}%</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              )
            }
          </GaBody>
          <p className="mt-3 text-xs text-muted-foreground">
            Each crash and its stack trace are in Crashlytics. A list by issue here needs the Crashlytics → BigQuery link.
          </p>
        </Panel>
      </div>
    </PageFrame>
  )
}

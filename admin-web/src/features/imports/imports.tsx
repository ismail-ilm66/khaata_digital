"use client"

import * as React from "react"
import Link from "next/link"
import { useRouter, useSearchParams } from "next/navigation"
import {
  ArrowLeftIcon,
  CheckCheckIcon,
  CheckIcon,
  EllipsisIcon,
  FileWarningIcon,
  PaperclipIcon,
  RotateCcwIcon,
  SearchXIcon,
  Trash2Icon,
} from "lucide-react"

import { useAdmin, useBackend } from "@/components/admin/admin-provider"
import { EmptyState, ErrorState, PageHeader, Pill, SkeletonRows } from "@/components/admin/bits"
import { run, useConfirm } from "@/components/admin/confirm"
import { FilterMenu, KeyHints, SearchBox, Segmented, useListSelection } from "@/components/admin/list-controls"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"
import { Skeleton } from "@/components/ui/skeleton"
import { useHotkeys } from "@/hooks/use-hotkeys"
import { isPendingIssue } from "@/lib/feedback"
import { ago, countryName, dateTime, fmt, kb, languageName, plural } from "@/lib/format"
import { filesFor, issueFacts, issueFormat, issueSearchText, issueStep, orphanFiles, problemFilters, problemName } from "@/lib/imports"
import { createStore } from "@/lib/store"
import type { ImportIssue } from "@/lib/types"
import { cn } from "@/lib/utils"
import { FileButtons } from "./file-actions"

type StateTab = "pending" | "done" | "all"
type ProblemFilter = (typeof problemFilters)[number][0]

const filters = createStore({ tab: "pending" as StateTab, problem: "all" as ProblemFilter, text: "" })
const issueHref = (id: string) => `/imports/?id=${encodeURIComponent(id)}`

export function ImportsRoute() {
  const id = useSearchParams().get("id")
  return id ? <ImportDetail id={id} /> : <ImportsList />
}

function ProblemPill({ m }: { m: ImportIssue }) {
  const p = problemName[m.problem] || { label: m.problem, tone: "blue" as const }
  return <Pill tone={p.tone}>{p.label}</Pill>
}

function useIssueActions() {
  const backend = useBackend()
  const confirm = useConfirm()
  return React.useMemo(
    () => ({
      toggle: (m: ImportIssue) =>
        run(() => backend.setImportIssueDone(m.id, !m.done), {
          success: m.done ? "Back to pending" : "Marked done",
          failure: "Couldn't save",
          undo: () => backend.setImportIssueDone(m.id, !!m.done),
        }),
      remove: async (m: ImportIssue) => {
        const ok = await confirm({
          title: "Delete this report?",
          description: "It can't be brought back. A file the user sent with it stays, under Sent files, until you delete it too.",
          action: "Delete report",
        })
        if (!ok) return false
        return run(() => backend.deleteImportIssue(m.id), { success: "Report deleted", failure: "Couldn't delete it" })
      },
    }),
    [backend, confirm],
  )
}

function ImportsList() {
  const router = useRouter()
  const { importIssues, importFiles, retry } = useAdmin()
  const [f, set] = filters.useStore()
  const actions = useIssueActions()
  const items = importIssues.data
  const pending = items.filter(isPendingIssue).length
  const text = f.text.trim().toLowerCase()
  const rows = items.filter(
    (m) =>
      (f.tab === "all" || (f.tab === "pending") === isPendingIssue(m)) &&
      (f.problem === "all" || m.problem === f.problem) &&
      (!text || issueSearchText(m).includes(text)),
  )
  const orphans = importIssues.status === "ready" && importFiles.status === "ready" ? orphanFiles(importFiles.data, items) : []
  const sel = useListSelection(rows)
  const open = (m: ImportIssue) => router.push(issueHref(m.id))
  useHotkeys({
    j: () => sel.move(1),
    k: () => sel.move(-1),
    Enter: () => sel.selected && open(sel.selected),
    e: () => sel.selected && void actions.toggle(sel.selected),
  })

  const loading = importIssues.status === "loading"
  let body: React.ReactNode
  if (loading) body = <SkeletonRows rows={5} />
  else if (importIssues.status === "error" && !items.length)
    body = <ErrorState title="Couldn't load import issues" error={importIssues.error!} onRetry={() => retry("importIssues")} />
  else if (!items.length)
    body = (
      <EmptyState icon={FileWarningIcon} title="No import issues yet">
        When an import isn&apos;t clean, the app sends the file&apos;s shape here (never its rows).
      </EmptyState>
    )
  else if (!rows.length && f.tab === "pending" && f.problem === "all" && !text)
    body = (
      <EmptyState icon={CheckCheckIcon} tone="green" title="No pending import issues" action={<Button variant="outline" size="sm" onClick={() => set({ tab: "done" })}>Show done ({items.length - pending})</Button>}>
        Every report is marked done.
      </EmptyState>
    )
  else if (!rows.length)
    body = (
      <EmptyState icon={SearchXIcon} title="Nothing matches" action={<Button variant="outline" size="sm" onClick={() => set({ problem: "all", text: "" })}>Clear filters</Button>}>
        No report here matches the filter or the search.
      </EmptyState>
    )
  else
    body = (
      <div className="divide-y">
        {rows.map((m) => {
          const files = filesFor(importFiles.data, m.id)
          return (
            <div
              key={m.id}
              data-row-id={m.id}
              role="link"
              tabIndex={0}
              onClick={() => open(m)}
              onKeyDown={(e) => e.key === "Enter" && open(m)}
              className={cn(
                "flex cursor-pointer items-center gap-3 px-4 py-3 text-[13.5px] hover:bg-accent/60 md:h-[58px] md:py-0",
                sel.selectedId === m.id && "bg-accent",
                m.done && "text-muted-foreground",
              )}
            >
              <div className="w-[110px] shrink-0 max-sm:w-auto">
                <ProblemPill m={m} />
              </div>
              <div className="min-w-0 flex-1">
                <div className={cn("truncate", !m.done && "font-semibold")}>
                  {issueFormat(m)} · .{m.extension || "?"} · while {issueStep(m)}
                </div>
                <div className="truncate text-xs text-muted-foreground">{issueFacts(m).join(" · ")}</div>
              </div>
              {files.length > 0 && (
                <span className="hidden items-center gap-1 text-xs text-muted-foreground sm:flex" title="The user sent the file">
                  <PaperclipIcon className="size-3.5" />
                  file sent
                </span>
              )}
              <span className="hidden w-[84px] truncate font-mono text-xs text-muted-foreground lg:block">{m.appVersion}</span>
              <span className="w-[72px] shrink-0 text-right text-xs whitespace-nowrap text-muted-foreground" title={dateTime(m.createdAt)}>
                {ago(m.createdAt)}
              </span>
              <IssueMenu m={m} />
            </div>
          )
        })}
      </div>
    )

  return (
    <PageFrame crumbs={[{ label: "Inbox" }, { label: "Import issues" }]} mobileCount={pending || null}>
      <PageHeader title="Import issues" description="Imports that weren't clean: the file's shape only, never a row of data. Mark one done once it's fixed." />
      {orphans.length > 0 && (
        <Link href="/files/?show=orphans" className="mb-3.5 flex items-center gap-2.5 rounded-[10px] bg-info-soft px-3.5 py-2.5 text-[13.5px] hover:opacity-90">
          <PaperclipIcon className="size-4 shrink-0 text-info" />
          <span className="flex-1">{plural(orphans.length, "file was", "files were")} sent without a report in this list.</span>
          <span className="font-semibold text-info">Sent files →</span>
        </Link>
      )}
      <div className="mb-3.5 flex flex-wrap items-center gap-2">
        <Segmented
          value={f.tab}
          onChange={(tab) => set({ tab })}
          options={[
            { value: "pending" as const, label: "Pending", count: loading ? null : pending },
            { value: "done" as const, label: "Done", count: loading ? null : items.length - pending },
            { value: "all" as const, label: "All", count: loading ? null : items.length },
          ]}
          className="max-md:w-full max-md:[&>button]:flex-1"
        />
        <SearchBox value={f.text} onChange={(t) => set({ text: t })} placeholder="Search columns, sheets, reasons" className="w-full md:w-[280px]" />
        <FilterMenu label="Problem" value={f.problem} onChange={(problem) => set({ problem })} options={problemFilters} allValue="all" />
      </div>
      <div className="overflow-hidden rounded-xl border bg-card shadow-sm">{body}</div>
      {!loading && rows.length > 0 && (
        <div className="mt-3 flex items-center gap-2 text-[12.5px] text-muted-foreground">
          <span>
            {rows.length} of {plural(items.length, "report", "reports")} · newest first
          </span>
          <span className="flex-1" />
          <KeyHints hints={[[["J", "K"], "move"], [["↵"], "open"], [["E"], "done"]]} />
        </div>
      )}
    </PageFrame>
  )
}

function IssueMenu({ m, trigger }: { m: ImportIssue; trigger?: React.ReactNode }) {
  const a = useIssueActions()
  const router = useRouter()
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild onClick={(e) => e.stopPropagation()}>
        {trigger ?? (
          <Button variant="ghost" size="icon-sm" aria-label="More actions" className="text-muted-foreground">
            <EllipsisIcon />
          </Button>
        )}
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" onClick={(e) => e.stopPropagation()}>
        <DropdownMenuItem onSelect={() => a.toggle(m)}>
          {m.done ? <RotateCcwIcon /> : <CheckIcon />}
          {m.done ? "Mark pending" : "Mark done"}
        </DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem
          variant="destructive"
          onSelect={async () => {
            if ((await a.remove(m)) && trigger) router.push("/imports/")
          }}
        >
          <Trash2Icon />
          Delete report
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

function ImportDetail({ id }: { id: string }) {
  const router = useRouter()
  const { importIssues, importFiles, retry } = useAdmin()
  const a = useIssueActions()
  const m = importIssues.data.find((x) => x.id === id)
  useHotkeys({ e: () => m && void a.toggle(m), Escape: () => router.push("/imports/") })

  let body: React.ReactNode
  if (importIssues.status === "loading")
    body = (
      <div className="max-w-3xl space-y-4">
        <Skeleton className="h-6 w-60" />
        <Skeleton className="h-4 w-96" />
        <Skeleton className="h-40 w-full rounded-xl" />
      </div>
    )
  else if (importIssues.status === "error" && !m) body = <ErrorState title="Couldn't load import issues" error={importIssues.error!} onRetry={() => retry("importIssues")} />
  else if (!m)
    body = (
      <EmptyState icon={SearchXIcon} title="This report isn't here" action={<Button variant="outline" size="sm" asChild><Link href="/imports/">Back to Import issues</Link></Button>}>
        It may have been deleted.
      </EmptyState>
    )
  else {
    const files = filesFor(importFiles.data, m.id)
    const n = (x?: number) => fmt(x || 0)
    const fields: [string, React.ReactNode][] = [
      ["Problem", <ProblemPill key="p" m={m} />],
      ["Format", issueFormat(m)],
      ["Extension", <span key="e" className="font-mono text-[12.5px]">.{m.extension || "?"}</span>],
      ["Step", `while ${issueStep(m)}`],
      ["Rows", n(m.rows)],
      ["Header row", (m.headerRow ?? -1) >= 0 ? `row ${(m.headerRow ?? 0) + 1}` : "no column names found"],
      ["Read", n(m.records)],
      ["Unreadable", n(m.unreadable)],
      ["Unpaired transfers", n(m.unpaired)],
      ["App version", <span key="v" className="font-mono text-[12.5px]">{m.appVersion || "–"}</span>],
      ["Device", m.system || "–"],
      ["Language", languageName(m.language) || "–"],
      ["Country", countryName(m.country) || "–"],
      ["Received", dateTime(m.createdAt)],
      ["Report id", <span key="id" className="truncate font-mono text-[12.5px] text-muted-foreground">{m.id}</span>],
    ]
    body = (
      <div className="grid max-w-5xl gap-3.5 lg:grid-cols-[minmax(0,1fr)_300px]">
        <div className="min-w-0 space-y-3.5">
          <section className="rounded-xl border bg-card p-[18px] shadow-sm">
            <div className="label-up mb-2.5">Columns{m.header?.length ? ` (${m.header.length})` : ""}</div>
            {m.header?.length ? (
              <div className="flex flex-wrap gap-1.5">
                {m.header.map((h, i) => (
                  <span key={i} dir="auto" className="inline-flex h-6 items-center rounded-md bg-muted px-2 font-mono text-[12.5px]">
                    {h || "·"}
                  </span>
                ))}
              </div>
            ) : (
              <p className="text-[13.5px] text-muted-foreground">No column names were sent.</p>
            )}
            {m.sheets?.length ? (
              <>
                <div className="label-up mt-5 mb-2.5">Sheets</div>
                <div className="flex flex-wrap gap-1.5">
                  {m.sheets.map((s, i) => (
                    <span key={i} dir="auto" className="inline-flex h-6 items-center rounded-md bg-muted px-2 font-mono text-[12.5px]">
                      {s || "·"}
                    </span>
                  ))}
                </div>
              </>
            ) : null}
            <div className="label-up mt-5 mb-2.5">Reason</div>
            {m.reason ? (
              <code className="block rounded-lg bg-muted px-3 py-2.5 font-mono text-[12.5px] leading-[1.55] break-words whitespace-pre-wrap">{m.reason}</code>
            ) : (
              <p className="text-[13.5px] text-muted-foreground">No reason recorded.</p>
            )}
          </section>
          <section className="rounded-xl border bg-card p-[18px] shadow-sm">
            <div className="label-up mb-2.5">File sent by the user</div>
            {files.length ? (
              <div className="grid gap-2">
                {files.map((file) => (
                  <div key={file.id} className="flex flex-wrap items-center gap-3 rounded-[10px] border px-3 py-2.5">
                    <PaperclipIcon className="size-4 shrink-0 text-muted-foreground" />
                    <div className="min-w-0 flex-1">
                      <div className="truncate font-semibold">{file.name || "file"}</div>
                      <div className="text-xs text-muted-foreground">
                        {[kb(file.size || 0), file.appVersion, ago(file.createdAt)].filter(Boolean).join(" · ")}
                      </div>
                    </div>
                    <FileButtons f={file} />
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-[13.5px] text-muted-foreground">
                {importFiles.status === "loading" ? "Looking for a file…" : "None. The user didn't send the file with this report."}
              </p>
            )}
          </section>
        </div>
        <aside className="rounded-xl border bg-card p-[18px] shadow-sm">
          <div className="label-up mb-3">Details</div>
          <dl className="grid grid-cols-[118px_minmax(0,1fr)] gap-x-3 gap-y-2.5 text-[13.5px]">
            {fields.map(([k, v]) => (
              <React.Fragment key={k}>
                <dt className="text-muted-foreground">{k}</dt>
                <dd className="flex min-w-0 items-center">{v}</dd>
              </React.Fragment>
            ))}
          </dl>
        </aside>
      </div>
    )
  }

  return (
    <PageFrame crumbs={[{ label: "Import issues", href: "/imports/" }, { label: m ? `${problemName[m.problem]?.label || m.problem} · ${issueFormat(m)}` : "Report" }]}>
      {m && (
        <div className="mb-5 flex flex-wrap items-start gap-3">
          <Button variant="ghost" size="icon-sm" className="-ml-1.5 md:hidden" asChild>
            <Link href="/imports/" aria-label="Back">
              <ArrowLeftIcon />
            </Link>
          </Button>
          <div className="min-w-0 flex-1 basis-64">
            <div className="mb-1.5 flex flex-wrap items-center gap-2">
              <ProblemPill m={m} />
              {m.done && <Pill tone="green">Done</Pill>}
              <span className="text-[13px] text-muted-foreground">{ago(m.createdAt)}</span>
            </div>
            <h1 className="text-[22px] leading-tight font-bold tracking-[-0.4px]">
              {issueFormat(m)} · .{m.extension || "?"} · while {issueStep(m)}
            </h1>
            <p className="mt-0.5 text-[13.5px] text-muted-foreground">{issueFacts(m).join(" · ")}</p>
          </div>
          <div className="flex gap-2">
            <Button variant="outline" size="sm" onClick={() => a.toggle(m)}>
              {m.done ? <RotateCcwIcon /> : <CheckIcon />}
              {m.done ? "Mark pending" : "Mark done"}
            </Button>
            <IssueMenu
              m={m}
              trigger={
                <Button variant="outline" size="icon-sm" aria-label="More">
                  <EllipsisIcon />
                </Button>
              }
            />
          </div>
        </div>
      )}
      {body}
    </PageFrame>
  )
}

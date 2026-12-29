"use client"

import * as React from "react"
import Link from "next/link"
import { useSearchParams } from "next/navigation"
import { PaperclipIcon, SearchXIcon } from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { EmptyState, ErrorState, PageHeader, Pill, SkeletonRows } from "@/components/admin/bits"
import { Segmented } from "@/components/admin/list-controls"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { FileButtons } from "@/features/imports/file-actions"
import { ago, dateTime, kb, plural } from "@/lib/format"
import { orphanFiles, problemName } from "@/lib/imports"

const formatShort: Record<string, string> = { hysabKytab: "Hysab Kitab", mapped: "Other CSV" }

export function SentFiles() {
  const { importFiles, importIssues, retry } = useAdmin()
  const params = useSearchParams()
  const [show, setShow] = React.useState<"all" | "orphans">(() => (params.get("show") === "orphans" ? "orphans" : "all"))
  const orphans = importIssues.status === "ready" ? orphanFiles(importFiles.data, importIssues.data) : []
  const orphanIds = new Set(orphans.map((f) => f.id))
  const rows = show === "orphans" ? orphans : importFiles.data
  const issueOf = (id?: string) => importIssues.data.find((m) => m.id === id)

  let body: React.ReactNode
  if (importFiles.status === "loading") body = <SkeletonRows rows={4} />
  else if (importFiles.status === "error" && !importFiles.data.length)
    body = <ErrorState title="Couldn't load sent files" error={importFiles.error!} onRetry={() => retry("importFiles")} />
  else if (!importFiles.data.length)
    body = (
      <EmptyState icon={PaperclipIcon} title="No files">
        When an import fails, the app offers to send the file, with consent. Sent files wait here until you delete them.
      </EmptyState>
    )
  else if (!rows.length)
    body = (
      <EmptyState icon={SearchXIcon} title="Every file has its report" action={<Button variant="outline" size="sm" onClick={() => setShow("all")}>Show all files</Button>} />
    )
  else
    body = (
      <div className="divide-y">
        {rows.map((f) => {
          const issue = issueOf(f.issueId)
          return (
            <div key={f.id} className="flex flex-wrap items-center gap-x-3 gap-y-2 px-4 py-3 text-[13.5px]">
              <span className="grid size-[26px] shrink-0 place-items-center rounded-[7px] bg-muted text-muted-foreground">
                <PaperclipIcon className="size-3.5" />
              </span>
              <div className="min-w-0 flex-1 basis-48">
                <div className="truncate font-semibold">{f.name || "file"}</div>
                <div className="truncate text-xs text-muted-foreground">
                  {[kb(f.size || 0), f.extension && `.${f.extension}`, f.format ? formatShort[f.format] || f.format : "", f.appVersion, `${f.chunks || 1} part${(f.chunks || 1) > 1 ? "s" : ""}`]
                    .filter(Boolean)
                    .join(" · ")}
                </div>
              </div>
              <div className="w-[170px] shrink-0 max-md:w-auto">
                {orphanIds.has(f.id) ? (
                  <Pill tone="amber" title="The report was deleted, or never arrived">No report</Pill>
                ) : issue ? (
                  <Link href={`/imports/?id=${encodeURIComponent(issue.id)}`} className="inline-flex items-center gap-1.5 text-[13px] text-primary hover:underline">
                    {problemName[issue.problem]?.label || issue.problem} report{issue.done ? " · done" : ""}
                  </Link>
                ) : (
                  <span className="text-xs text-muted-foreground">…</span>
                )}
              </div>
              <span className="w-[72px] shrink-0 text-right text-xs whitespace-nowrap text-muted-foreground" title={dateTime(f.createdAt)}>
                {ago(f.createdAt)}
              </span>
              <FileButtons f={f} />
            </div>
          )
        })}
      </div>
    )

  return (
    <PageFrame crumbs={[{ label: "Inbox" }, { label: "Sent files" }]}>
      <PageHeader
        title="Sent files"
        description="Files users agreed to send when an import failed (newest 200). Only the team can open them; delete each once its import is fixed."
      />
      <div className="mb-3.5 flex flex-wrap items-center gap-2">
        <Segmented
          value={show}
          onChange={setShow}
          options={[
            { value: "all" as const, label: "All", count: importFiles.status === "loading" ? null : importFiles.data.length },
            { value: "orphans" as const, label: "Without a report", count: importIssues.status === "ready" ? orphans.length : null },
          ]}
        />
      </div>
      <div className="overflow-hidden rounded-xl border bg-card shadow-sm">{body}</div>
      {importFiles.status === "ready" && rows.length > 0 && (
        <p className="mt-3 text-[12.5px] text-muted-foreground">
          {plural(rows.length, "file", "files")} · a download puts the parts back together in order; a delete removes the file and all its parts at once.
        </p>
      )}
    </PageFrame>
  )
}

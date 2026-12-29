"use client"

import * as React from "react"
import { toast } from "sonner"
import { DownloadIcon, Loader2Icon, Trash2Icon } from "lucide-react"

import { useBackend } from "@/components/admin/admin-provider"
import { useConfirm } from "@/components/admin/confirm"
import { Button } from "@/components/ui/button"
import { fileName } from "@/lib/imports"
import { createStore } from "@/lib/store"
import { errorText, toAdminError, type ImportFile } from "@/lib/types"

type Job = { kind: "download" | "delete"; done: number; total: number }

/** Jobs by file id: the same progress shows on the report and on Sent files. */
const jobs = createStore<Record<string, Job>>({})

const setJob = (id: string, job: Job | null) =>
  jobs.set((all) => {
    const next = { ...all }
    if (job) next[id] = job
    else delete next[id]
    return next
  })

export function useFileActions() {
  const backend = useBackend()
  const confirm = useConfirm()
  const [all] = jobs.useStore()

  const download = React.useCallback(
    async (f: ImportFile) => {
      if (jobs.get()[f.id]) return
      setJob(f.id, { kind: "download", done: 0, total: f.chunks || 1 })
      try {
        // Reassembled from chunks/{i} in order, then saved by the browser.
        const blob = await backend.downloadFile(f, (done, total) => setJob(f.id, { kind: "download", done, total }))
        const a = document.createElement("a")
        a.href = URL.createObjectURL(blob)
        a.download = fileName(f)
        a.click()
        setTimeout(() => URL.revokeObjectURL(a.href), 10000)
        toast.success("Downloaded", { description: fileName(f) })
      } catch (e) {
        toast.error("Couldn't download the file", { description: errorText(toAdminError(e)) })
      } finally {
        setJob(f.id, null)
      }
    },
    [backend],
  )

  const remove = React.useCallback(
    async (f: ImportFile) => {
      if (jobs.get()[f.id]) return false
      const ok = await confirm({
        title: `Delete ${f.name || "this file"}?`,
        description: "Do this once the import is fixed. The file and all its parts are deleted together; it can't be undone.",
        action: "Delete file",
      })
      if (!ok) return false
      setJob(f.id, { kind: "delete", done: 0, total: 2 })
      try {
        const { chunks } = await backend.deleteFile(f, (done, total) => setJob(f.id, { kind: "delete", done, total }))
        toast.success("File deleted", {
          description: chunks ? fileName(f) : "Its parts were already gone (an earlier delete stopped half way); the leftover entry is removed.",
        })
        return true
      } catch (e) {
        // One batch: nothing was deleted, so it's safe to try again.
        toast.error("Couldn't delete the file", { description: `${errorText(toAdminError(e))}. Nothing was deleted; try again.` })
        return false
      } finally {
        setJob(f.id, null)
      }
    },
    [backend, confirm],
  )

  return { jobs: all, download, remove }
}

/** Download and Delete for one file, with progress while working. */
export function FileButtons({ f, size = "sm" }: { f: ImportFile; size?: "sm" | "xs" }) {
  const { jobs: all, download, remove } = useFileActions()
  const job = all[f.id]
  const busy = !!job
  return (
    <div className="flex shrink-0 items-center gap-1.5" onClick={(e) => e.stopPropagation()}>
      <Button
        variant="outline"
        size={size}
        disabled={busy}
        onClick={() => download(f)}
        className="min-w-[104px] tabular"
        title={job?.kind === "download" ? `Downloading part ${Math.min(job.done + 1, job.total)} of ${job.total}` : undefined}
      >
        {job?.kind === "download" ? <Loader2Icon className="animate-spin" /> : <DownloadIcon />}
        {job?.kind === "download" ? job.total > 1 ? `${Math.min(job.done + 1, job.total)} of ${job.total}` : "Getting…" : "Download"}
      </Button>
      <Button
        variant="ghost"
        size={size}
        disabled={busy}
        onClick={() => remove(f)}
        className="min-w-[88px] text-destructive hover:bg-destructive-soft hover:text-destructive"
      >
        {job?.kind === "delete" ? <Loader2Icon className="animate-spin" /> : <Trash2Icon />}
        {job?.kind === "delete" ? (job.done === 0 ? "Finding…" : "Deleting…") : "Delete"}
      </Button>
    </div>
  )
}

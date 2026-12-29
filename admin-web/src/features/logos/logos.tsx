"use client"

import * as React from "react"
import { Loader2Icon } from "lucide-react"

import { useAdmin, useBackend } from "@/components/admin/admin-provider"
import { ErrorState, PageHeader, Pill } from "@/components/admin/bits"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { Skeleton } from "@/components/ui/skeleton"
import { Textarea } from "@/components/ui/textarea"
import { parseLogoKeys } from "@/lib/imports"
import { errorText, toAdminError } from "@/lib/types"
import { toast } from "sonner"

/** Bank logos taken down without an app update (DECISIONS #199): config/logos.hidden. */
export function BankLogos() {
  const { hiddenLogos, retry } = useAdmin()
  const backend = useBackend()
  const saved = hiddenLogos.data
  const [draft, setDraft] = React.useState<string | null>(null)
  const [note, setNote] = React.useState("")
  const [saving, setSaving] = React.useState(false)
  // What's typed wins over a live update; until then, show what's saved.
  const text = draft ?? saved.join(", ")
  const keys = parseLogoKeys(text)
  const dirty = draft !== null && keys.join(",") !== saved.join(",")

  const save = async (e: React.FormEvent) => {
    e.preventDefault()
    setSaving(true)
    try {
      await backend.saveHiddenLogos(keys)
      setDraft(null)
      const msg = keys.length ? `Saved. ${keys.length} logo${keys.length > 1 ? "s" : ""} hidden in the app within moments.` : "Saved. Every logo shows."
      setNote(msg)
      toast.success("Bank logos saved", { description: msg })
    } catch (err) {
      const msg = `Couldn't save: ${errorText(toAdminError(err))}`
      setNote(msg)
      toast.error("Couldn't save the bank logos", { description: errorText(toAdminError(err)) })
    } finally {
      setSaving(false)
    }
  }

  return (
    <PageFrame crumbs={[{ label: "App" }, { label: "Bank logos" }]}>
      <PageHeader title="Bank logos" description="Take a bank's or wallet's logo out of the app without an update." />
      <form onSubmit={save} className="max-w-3xl rounded-xl border bg-card p-5 shadow-sm">
        <h2 className="text-base font-bold">Logos taken down</h2>
        <p className="mt-1 text-[13.5px] text-muted-foreground">
          If a bank or wallet asks us to remove its logo, add its key here (e.g. <code className="font-mono text-[12.5px]">meezan</code>,{" "}
          <code className="font-mono text-[12.5px]">hbl</code>, <code className="font-mono text-[12.5px]">jazzcash</code>; keys are in{" "}
          <code className="font-mono text-[12.5px]">account_presets.dart</code>). The app shows initials instead, within moments, even for people who
          don&apos;t update. Remove a key to bring its logo back.
        </p>
        {hiddenLogos.status === "loading" ? (
          <Skeleton className="mt-4 h-[72px] w-full rounded-[10px]" />
        ) : hiddenLogos.status === "error" && draft === null && !saved.length ? (
          <ErrorState title="Couldn't read the list" error={hiddenLogos.error!} onRetry={() => retry("hiddenLogos")} className="py-8" />
        ) : (
          <>
            <Textarea
              value={text}
              onChange={(e) => setDraft(e.target.value)}
              rows={3}
              placeholder="No logos taken down"
              className="mt-4 font-mono text-[13px]"
              aria-label="Logo keys, separated by commas or spaces"
            />
            <div className="mt-2.5 flex min-h-6 flex-wrap gap-1.5">
              {keys.map((k) => (
                <Pill key={k} tone={saved.includes(k) ? "red" : "amber"} title={saved.includes(k) ? "Hidden now" : "Hidden once you save"}>
                  {k}
                </Pill>
              ))}
              {!keys.length && <span className="text-[13px] text-muted-foreground">Every logo shows.</span>}
            </div>
          </>
        )}
        <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
          <span className="text-[13px] text-muted-foreground">{dirty ? "Not saved yet." : note}</span>
          <div className="flex gap-2">
            {dirty && (
              <Button type="button" variant="ghost" onClick={() => setDraft(null)}>
                Discard
              </Button>
            )}
            <Button type="submit" disabled={saving || hiddenLogos.status === "loading" || !dirty}>
              {saving && <Loader2Icon className="animate-spin" />}
              Save
            </Button>
          </div>
        </div>
      </form>
    </PageFrame>
  )
}

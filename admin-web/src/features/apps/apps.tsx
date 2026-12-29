"use client"

import * as React from "react"
import { ChevronDownIcon, EllipsisIcon, EyeIcon, EyeOffIcon, LayoutGridIcon, Loader2Icon, PencilIcon, PlusIcon, Trash2Icon } from "lucide-react"

import { useAdmin, useBackend } from "@/components/admin/admin-provider"
import { EmptyState, ErrorState, PageHeader, Pill } from "@/components/admin/bits"
import { run, useConfirm } from "@/components/admin/confirm"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Skeleton } from "@/components/ui/skeleton"
import { Switch } from "@/components/ui/switch"
import { LANGS, localText, sortApps } from "@/lib/imports"
import { type Lang, type PromotedApp, type PromotedAppInput } from "@/lib/types"
import { cn } from "@/lib/utils"

function AppIcon({ a, className }: { a: Pick<PromotedApp, "icon" | "name">; className?: string }) {
  const [broken, setBroken] = React.useState(false)
  const letter = (localText(a.name) || "?").charAt(0).toUpperCase()
  const box = cn("grid size-[52px] shrink-0 place-items-center rounded-[14px] bg-primary-soft text-xl font-extrabold text-primary", className)
  if (a.icon && !broken) {
    // eslint-disable-next-line @next/next/no-img-element
    return <img src={a.icon} alt="" referrerPolicy="no-referrer" onError={() => setBroken(true)} className={cn(box, "object-cover")} />
  }
  return <div className={box}>{letter}</div>
}

export function OurApps() {
  const { apps, retry } = useAdmin()
  const backend = useBackend()
  const confirm = useConfirm()
  const [editing, setEditing] = React.useState<PromotedApp | "new" | null>(null)
  const list = sortApps(apps.data)

  const remove = async (a: PromotedApp) => {
    const ok = await confirm({
      title: `Delete ${localText(a.name) || "this app"}?`,
      description: "It disappears from Kharcha's More tab straight away. It can't be brought back; to take it off for a while, Hide it instead.",
      action: "Delete app",
    })
    if (ok) await run(() => backend.deleteApp(a.id), { success: "App deleted", failure: "Couldn't delete it" })
  }
  const toggle = (a: PromotedApp) =>
    run(() => backend.setAppVisible(a.id, a.visible === false), {
      success: a.visible === false ? "Shown on More" : "Hidden from More",
      failure: "Couldn't save",
      undo: () => backend.setAppVisible(a.id, a.visible !== false),
    })

  let body: React.ReactNode
  if (apps.status === "loading")
    body = (
      <div className="grid gap-2.5">
        {[0, 1].map((i) => (
          <div key={i} className="flex gap-3.5 rounded-xl border bg-card p-4">
            <Skeleton className="size-[52px] rounded-[14px]" />
            <div className="flex-1 space-y-2">
              <Skeleton className="h-4 w-40" />
              <Skeleton className="h-3 w-64" />
            </div>
          </div>
        ))}
      </div>
    )
  else if (apps.status === "error" && !apps.data.length)
    body = (
      <div className="rounded-xl border bg-card shadow-sm">
        <ErrorState title="Couldn't load the apps" error={apps.error!} onRetry={() => retry("apps")} />
      </div>
    )
  else if (!list.length)
    body = (
      <div className="rounded-xl border bg-card shadow-sm">
        <EmptyState
          icon={LayoutGridIcon}
          title="No apps yet"
          action={
            <Button size="sm" onClick={() => setEditing("new")}>
              <PlusIcon />
              Add app
            </Button>
          }
        >
          Add one and it appears on Kharcha&apos;s More tab, under More apps from us.
        </EmptyState>
      </div>
    )
  else
    body = (
      <div className="grid gap-2.5">
        {list.map((a) => {
          const others = LANGS.filter(([l]) => localText(a.name, l)).map(([, n]) => n)
          const hidden = a.visible === false
          return (
            <article key={a.id} className={cn("flex gap-3.5 rounded-xl border bg-card p-4 shadow-sm", hidden && "opacity-70")}>
              <AppIcon a={a} />
              <div className="min-w-0 flex-1">
                <div className="mb-1 flex flex-wrap items-center gap-2 text-[13px] text-muted-foreground">
                  <span className="rounded-md bg-muted px-1.5 font-mono text-xs">#{Number(a.order || 0)}</span>
                  {hidden ? <Pill>Hidden</Pill> : <Pill tone="green">Shown</Pill>}
                  {others.length > 0 && <span>Also in {others.join(", ")}</span>}
                </div>
                <h3 className="truncate text-base font-bold">{localText(a.name) || <span className="text-muted-foreground">No name</span>}</h3>
                <p className="truncate text-sm text-muted-foreground">{localText(a.tagline)}</p>
                <div className="mt-1.5 grid gap-0.5 text-[12.5px] text-muted-foreground">
                  {a.android ? (
                    <span className="truncate">
                      Google Play:{" "}
                      <a href={a.android} target="_blank" rel="noopener" className="text-primary hover:underline">
                        {a.android}
                      </a>
                    </span>
                  ) : (
                    <span>No Google Play link: not shown on Android</span>
                  )}
                  {a.ios ? (
                    <span className="truncate">
                      App Store:{" "}
                      <a href={a.ios} target="_blank" rel="noopener" className="text-primary hover:underline">
                        {a.ios}
                      </a>
                    </span>
                  ) : (
                    <span>No App Store link: not shown on iPhone</span>
                  )}
                </div>
              </div>
              <div className="flex shrink-0 items-start gap-1.5">
                <Button variant="outline" size="sm" onClick={() => setEditing(a)} className="max-sm:hidden">
                  <PencilIcon />
                  Edit
                </Button>
                <DropdownMenu>
                  <DropdownMenuTrigger asChild>
                    <Button variant="ghost" size="icon-sm" aria-label="More actions">
                      <EllipsisIcon />
                    </Button>
                  </DropdownMenuTrigger>
                  <DropdownMenuContent align="end">
                    <DropdownMenuItem onSelect={() => setEditing(a)}>
                      <PencilIcon />
                      Edit
                    </DropdownMenuItem>
                    <DropdownMenuItem onSelect={() => toggle(a)}>
                      {hidden ? <EyeIcon /> : <EyeOffIcon />}
                      {hidden ? "Show" : "Hide"}
                    </DropdownMenuItem>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem variant="destructive" onSelect={() => remove(a)}>
                      <Trash2Icon />
                      Delete
                    </DropdownMenuItem>
                  </DropdownMenuContent>
                </DropdownMenu>
              </div>
            </article>
          )
        })}
      </div>
    )

  return (
    <PageFrame crumbs={[{ label: "App" }, { label: "Our apps" }]}>
      <PageHeader title="Our apps" description="Shown on Kharcha's More tab, under More apps from us, in this order. Changes appear in the app straight away.">
        <Button onClick={() => setEditing("new")}>
          <PlusIcon />
          Add app
        </Button>
      </PageHeader>
      {body}
      <AppDialog editing={editing} nextOrder={list.length + 1} onClose={() => setEditing(null)} />
    </PageFrame>
  )
}

type Form = Record<string, string> & { order: string }

function toForm(a: PromotedApp | null, nextOrder: number): { f: Form; visible: boolean } {
  const f: Form = { order: String(Number(a?.order ?? nextOrder)), icon: a?.icon || "", android: a?.android || "", ios: a?.ios || "" }
  for (const l of ["en", ...LANGS.map(([x]) => x)] as Lang[]) {
    f[`name_${l}`] = localText(a?.name, l)
    f[`tagline_${l}`] = localText(a?.tagline, l)
  }
  return { f, visible: a?.visible !== false }
}

/** Today's readForm: English plus any other language filled in; links must be https. */
function readForm(f: Form, visible: boolean): PromotedAppInput {
  const texts = (k: string) =>
    Object.fromEntries((["en", ...LANGS.map(([l]) => l)] as Lang[]).map((l) => [l, (f[`${k}_${l}`] || "").trim()]).filter(([, t]) => t))
  const link = (k: "icon" | "android" | "ios") => {
    const u = (f[k] || "").trim()
    if (u && !u.startsWith("https://")) throw new Error(`The ${k === "ios" ? "App Store" : k === "icon" ? "icon" : "Google Play"} address must start with https://`)
    return u
  }
  return {
    name: texts("name"),
    tagline: texts("tagline"),
    icon: link("icon"),
    android: link("android"),
    ios: link("ios"),
    order: Math.round(Number(f.order) || 0),
    visible,
  }
}

function AppDialog({ editing, nextOrder, onClose }: { editing: PromotedApp | "new" | null; nextOrder: number; onClose: () => void }) {
  const open = editing !== null
  return (
    <Dialog open={open} onOpenChange={(o) => !o && onClose()}>
      <DialogContent className="max-h-[calc(100svh-2rem)] overflow-y-auto p-5 sm:max-w-[560px]">
        {open && <AppForm key={editing === "new" ? "new" : editing.id} app={editing === "new" ? null : editing} nextOrder={nextOrder} onClose={onClose} />}
      </DialogContent>
    </Dialog>
  )
}

function Field({ label, hint, children }: { label: string; hint?: string; children: React.ReactNode }) {
  return (
    <div className="grid gap-1.5">
      <Label className="text-[13px] font-semibold text-muted-foreground">{label}</Label>
      {children}
      {hint && <p className="text-xs text-muted-foreground">{hint}</p>}
    </div>
  )
}

function AppForm({ app, nextOrder, onClose }: { app: PromotedApp | null; nextOrder: number; onClose: () => void }) {
  const backend = useBackend()
  // A form of its own: live updates to the list don't wipe what's typed.
  const initial = React.useMemo(() => toForm(app, nextOrder), [app, nextOrder])
  const [f, setF] = React.useState<Form>(initial.f)
  const [visible, setVisible] = React.useState(initial.visible)
  const [langsOpen, setLangsOpen] = React.useState(() => LANGS.some(([l]) => localText(app?.name, l)))
  const [error, setError] = React.useState("")
  const [saving, setSaving] = React.useState(false)
  const bind = (k: string) => ({ value: f[k] || "", onChange: (e: React.ChangeEvent<HTMLInputElement>) => setF((s) => ({ ...s, [k]: e.target.value })) })

  const save = async (e: React.FormEvent) => {
    e.preventDefault()
    setError("")
    let data: PromotedAppInput
    try {
      data = readForm(f, visible)
    } catch (err) {
      setError((err as Error).message)
      return
    }
    setSaving(true)
    const ok = await run(() => backend.saveApp(app?.id ?? null, data), { success: app ? "App saved" : "App added", failure: "Couldn't save" }).catch(() => false)
    setSaving(false)
    if (ok) onClose()
    else setError("Couldn't save. Check the fields and try again.")
  }

  return (
    <form onSubmit={save} className="grid gap-4">
      <DialogHeader>
        <DialogTitle className="text-[17px] font-bold">{app ? `Edit ${localText(app.name) || "app"}` : "Add an app"}</DialogTitle>
        <DialogDescription>Shown on Kharcha&apos;s More tab when it has a name and a store link for that phone.</DialogDescription>
      </DialogHeader>
      <div className="grid gap-3 sm:grid-cols-2">
        <Field label="Name">
          <Input required maxLength={40} {...bind("name_en")} />
        </Field>
        <Field label="One line about it">
          <Input maxLength={60} {...bind("tagline_en")} />
        </Field>
      </div>
      <div className="rounded-xl border">
        <button type="button" onClick={() => setLangsOpen((o) => !o)} className="flex w-full items-center gap-2 px-3 py-2.5 text-left text-sm font-bold">
          <span className="flex-1">
            Other languages <span className="text-xs font-medium text-muted-foreground">(empty ones show the English)</span>
          </span>
          <ChevronDownIcon className={cn("size-4 text-muted-foreground transition-transform", langsOpen && "rotate-180")} />
        </button>
        {langsOpen && (
          <div className="grid gap-3 border-t px-3 py-3">
            {LANGS.map(([l, n]) => (
              <div key={l} className="grid gap-3 sm:grid-cols-2">
                <Field label={`${n} name`}>
                  <Input maxLength={40} dir="auto" {...bind(`name_${l}`)} />
                </Field>
                <Field label={`${n} line`}>
                  <Input maxLength={60} dir="auto" {...bind(`tagline_${l}`)} />
                </Field>
              </div>
            ))}
          </div>
        )}
      </div>
      <Field label="Icon address" hint="On the app's Play page, right-click the icon → Copy image address. Square, 96 px or more.">
        <div className="flex items-center gap-2.5">
          <AppIcon a={{ icon: f.icon, name: { en: f.name_en } }} className="size-9 rounded-[10px] text-base" />
          <Input type="url" maxLength={500} placeholder="https://play-lh.googleusercontent.com/…" {...bind("icon")} />
        </div>
      </Field>
      <Field label="Google Play link">
        <Input type="url" maxLength={300} placeholder="https://play.google.com/store/apps/details?id=…" {...bind("android")} />
      </Field>
      <Field label="App Store link">
        <Input type="url" maxLength={300} placeholder="https://apps.apple.com/app/id…" {...bind("ios")} />
      </Field>
      <div className="grid items-end gap-3 sm:grid-cols-2">
        <Field label="Order (lower comes first)">
          <Input type="number" step={1} {...bind("order")} />
        </Field>
        <label className="flex h-8 items-center gap-2.5 text-sm font-semibold">
          <Switch checked={visible} onCheckedChange={setVisible} />
          Show in the app
        </label>
      </div>
      {error && <p className="text-[13px] text-destructive">{error}</p>}
      <DialogFooter className="-mx-5 -mb-5 px-5">
        <Button type="button" variant="outline" onClick={onClose}>
          Cancel
        </Button>
        <Button type="submit" disabled={saving}>
          {saving && <Loader2Icon className="animate-spin" />}
          Save
        </Button>
      </DialogFooter>
    </form>
  )
}


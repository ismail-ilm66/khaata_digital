"use client"

import { useRouter } from "next/navigation"
import { useTheme } from "next-themes"
import { ChartLineIcon, LogOutIcon, MonitorIcon, MoonIcon, RefreshCwIcon, SunIcon } from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { KindIcon } from "@/components/admin/bits"
import { useInsights } from "@/components/admin/insights-provider"
import { NAV } from "@/components/admin/nav"
import {
  Command,
  CommandDialog,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
  CommandSeparator,
} from "@/components/ui/command"
import { isPendingFeedback, waitingFirst } from "@/lib/feedback"
import { issueFormat, problemName } from "@/lib/imports"

/** ⌘K: go anywhere, run the common actions, jump to a conversation. */
export function CommandPalette({ open, onOpenChange }: { open: boolean; onOpenChange: (o: boolean) => void }) {
  const router = useRouter()
  const { setTheme } = useTheme()
  const { feedback, importIssues, signOut } = useAdmin()
  const ins = useInsights()
  const go = (fn: () => void) => {
    onOpenChange(false)
    fn()
  }
  const pending = feedback.data.filter(isPendingFeedback).sort((a, b) => waitingFirst(b) - waitingFirst(a)).slice(0, 30)
  const issues = importIssues.data.filter((m) => !m.done).slice(0, 15)

  return (
    <CommandDialog open={open} onOpenChange={onOpenChange} title="Search" description="Go to a page, run an action or open a conversation">
      <Command>
      <CommandInput placeholder="Search pages, actions, feedback…" />
      <CommandList>
        <CommandEmpty>Nothing matches.</CommandEmpty>
        <CommandGroup heading="Go to">
          {NAV.map((n) => (
            <CommandItem key={n.id} value={`go ${n.label}`} onSelect={() => go(() => router.push(n.href))}>
              <n.icon />
              {n.label}
            </CommandItem>
          ))}
        </CommandGroup>
        <CommandSeparator />
        <CommandGroup heading="Actions">
          {ins.connected ? (
            <CommandItem value="refresh google analytics insights" onSelect={() => go(() => { ins.refresh(); router.push("/insights/") })}>
              <RefreshCwIcon />
              Refresh Google Analytics
            </CommandItem>
          ) : (
            <CommandItem value="connect google analytics" onSelect={() => go(() => void ins.connect())}>
              <ChartLineIcon />
              {ins.ended ? "Reconnect Google Analytics" : "Connect Google Analytics"}
            </CommandItem>
          )}
          <CommandItem value="theme light" onSelect={() => go(() => setTheme("light"))}>
            <SunIcon />
            Light theme
          </CommandItem>
          <CommandItem value="theme dark" onSelect={() => go(() => setTheme("dark"))}>
            <MoonIcon />
            Dark theme
          </CommandItem>
          <CommandItem value="theme system" onSelect={() => go(() => setTheme("system"))}>
            <MonitorIcon />
            Theme like the system
          </CommandItem>
          <CommandItem value="sign out" onSelect={() => go(() => void signOut())}>
            <LogOutIcon />
            Sign out
          </CommandItem>
        </CommandGroup>
        {pending.length > 0 && (
          <>
            <CommandSeparator />
            <CommandGroup heading="Pending feedback">
              {pending.map((m) => (
                <CommandItem
                  key={m.id}
                  value={`feedback ${m.id} ${m.text} ${m.contact ?? ""}`}
                  onSelect={() => go(() => router.push(`/feedback/?id=${encodeURIComponent(m.id)}`))}
                >
                  <KindIcon kind={m.kind} className="size-5 rounded-md" />
                  <span className="truncate">{m.text}</span>
                </CommandItem>
              ))}
            </CommandGroup>
          </>
        )}
        {issues.length > 0 && (
          <>
            <CommandSeparator />
            <CommandGroup heading="Pending import issues">
              {issues.map((m) => (
                <CommandItem
                  key={m.id}
                  value={`import ${m.id} ${m.problem} ${issueFormat(m)} ${m.extension ?? ""} ${m.reason ?? ""}`}
                  onSelect={() => go(() => router.push(`/imports/?id=${encodeURIComponent(m.id)}`))}
                >
                  <span className="truncate">
                    {problemName[m.problem]?.label || m.problem}: {issueFormat(m)} .{m.extension || "?"}
                  </span>
                </CommandItem>
              ))}
            </CommandGroup>
          </>
        )}
      </CommandList>
      </Command>
    </CommandDialog>
  )
}

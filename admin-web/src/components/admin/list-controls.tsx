"use client"

import * as React from "react"
import { ArrowDownUpIcon, CirclePlusIcon, SearchIcon, XIcon } from "lucide-react"

import { Count } from "@/components/admin/bits"
import { Button } from "@/components/ui/button"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"
import { Kbd } from "@/components/ui/kbd"
import { useHotkeys } from "@/hooks/use-hotkeys"
import { cn } from "@/lib/utils"

/** Pending / Done / All, with counts (shadcn Tabs look, as a segmented control). */
export function Segmented<V extends string | number>({
  value,
  onChange,
  options,
  className,
  stretch,
}: {
  value: V
  onChange: (v: V) => void
  options: { value: V; label: string; count?: number | null }[]
  className?: string
  stretch?: boolean
}) {
  return (
    <div role="tablist" className={cn("inline-flex h-[34px] shrink-0 items-center gap-0.5 rounded-[9px] bg-muted p-[3px]", stretch && "flex w-full", className)}>
      {options.map((o) => {
        const on = o.value === value
        return (
          <button
            key={String(o.value)}
            type="button"
            role="tab"
            aria-selected={on}
            onClick={() => onChange(o.value)}
            className={cn(
              "inline-flex h-7 items-center justify-center gap-1.5 rounded-md px-2.5 text-[13px] font-semibold whitespace-nowrap text-muted-foreground transition-colors",
              on && "bg-card text-foreground shadow-sm dark:bg-[#2c2c2c]",
              stretch && "flex-1",
            )}
          >
            {o.label}
            {o.count != null && <Count value={o.count} className="h-[18px] min-w-[18px] bg-transparent px-0.5 text-[11px]" />}
          </button>
        )
      })}
    </div>
  )
}

/** A search field; "/" focuses it. */
export function SearchBox({ value, onChange, placeholder, className }: { value: string; onChange: (v: string) => void; placeholder: string; className?: string }) {
  const ref = React.useRef<HTMLInputElement>(null)
  useHotkeys({ "/": () => ref.current?.focus() })
  return (
    <label
      className={cn(
        "flex h-[34px] min-w-0 items-center gap-2 rounded-lg border border-input bg-card px-2.5 text-[13.5px] shadow-sm focus-within:border-primary focus-within:ring-3 focus-within:ring-ring",
        className,
      )}
    >
      <SearchIcon className="size-3.5 shrink-0 text-muted-foreground" />
      <input
        ref={ref}
        value={value}
        onChange={(e) => onChange(e.target.value)}
        onKeyDown={(e) => {
          if (e.key === "Escape") {
            onChange("")
            ref.current?.blur()
          }
        }}
        placeholder={placeholder}
        className="min-w-0 flex-1 bg-transparent outline-none placeholder:text-muted-foreground"
        type="search"
        aria-label={placeholder}
      />
      {value ? (
        <button type="button" onClick={() => onChange("")} aria-label="Clear search" className="text-muted-foreground hover:text-foreground">
          <XIcon className="size-3.5" />
        </button>
      ) : (
        <Kbd className="border font-mono text-[11px]">/</Kbd>
      )}
    </label>
  )
}

/** A dashed "+ Kind" button that becomes "Kind: Ideas" once set. */
export function FilterMenu<V extends string>({
  label,
  value,
  onChange,
  options,
  allValue,
}: {
  label: string
  value: V
  onChange: (v: V) => void
  options: readonly (readonly [V, string])[]
  allValue: V
}) {
  const current = options.find(([v]) => v === value)?.[1]
  const set = value !== allValue
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="outline" size="sm" className={cn("h-[30px] shadow-none", !set && "border-dashed bg-transparent")}>
          {set ? (
            <>
              {label}: <span className="text-primary">{current}</span>
            </>
          ) : (
            <>
              <CirclePlusIcon />
              {label}
            </>
          )}
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start" className="min-w-44">
        <DropdownMenuLabel className="text-xs text-muted-foreground">{label}</DropdownMenuLabel>
        <DropdownMenuRadioGroup value={value} onValueChange={(v) => onChange(v as V)}>
          {options.map(([v, l]) => (
            <DropdownMenuRadioItem key={v} value={v}>
              {l}
            </DropdownMenuRadioItem>
          ))}
        </DropdownMenuRadioGroup>
        {set && (
          <>
            <DropdownMenuSeparator />
            <DropdownMenuItem onSelect={() => onChange(allValue)} className="text-muted-foreground">
              <XIcon />
              Clear
            </DropdownMenuItem>
          </>
        )}
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

export function SortMenu<V extends string>({ value, onChange, options }: { value: V; onChange: (v: V) => void; options: readonly (readonly [V, string])[] }) {
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="outline" size="sm" className="h-[30px]">
          <ArrowDownUpIcon />
          {options.find(([v]) => v === value)?.[1]}
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="min-w-44">
        <DropdownMenuLabel className="text-xs text-muted-foreground">Sort</DropdownMenuLabel>
        <DropdownMenuRadioGroup value={value} onValueChange={(v) => onChange(v as V)}>
          {options.map(([v, l]) => (
            <DropdownMenuRadioItem key={v} value={v}>
              {l}
            </DropdownMenuRadioItem>
          ))}
        </DropdownMenuRadioGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

/** "J K move · ↵ open · E done" */
export function KeyHints({ hints }: { hints: [string[], string][] }) {
  return (
    <span className="hidden items-center gap-1 md:flex">
      {hints.map(([keys, label]) => (
        <React.Fragment key={label}>
          {keys.map((k) => (
            <Kbd key={k} className="border font-mono text-[11px]">
              {k}
            </Kbd>
          ))}
          <span className="mr-2.5 last:mr-0">{label}</span>
        </React.Fragment>
      ))}
    </span>
  )
}

/** Keeps a list's keyboard selection on a row that still exists. */
export function useListSelection<T extends { id: string }>(rows: T[]) {
  const [selectedId, setSelectedId] = React.useState<string | null>(null)
  const index = selectedId ? rows.findIndex((r) => r.id === selectedId) : -1
  const move = (d: number) => {
    if (!rows.length) return
    const i = index < 0 ? (d > 0 ? 0 : rows.length - 1) : Math.min(rows.length - 1, Math.max(0, index + d))
    setSelectedId(rows[i].id)
    requestAnimationFrame(() => document.querySelector(`[data-row-id="${CSS.escape(rows[i].id)}"]`)?.scrollIntoView({ block: "nearest" }))
  }
  return { selected: index >= 0 ? rows[index] : null, selectedId: index >= 0 ? selectedId : null, setSelectedId, move }
}

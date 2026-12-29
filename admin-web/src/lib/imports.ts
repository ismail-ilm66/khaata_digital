import type { ImportFile, ImportIssue, Lang, Localised, PromotedApp } from "@/lib/types"

export const problemName: Record<string, { label: string; tone: "red" | "amber" | "blue" }> = {
  failed: { label: "Failed", tone: "red" },
  unreadable: { label: "Unreadable", tone: "red" },
  empty: { label: "Nothing read", tone: "amber" },
  partial: { label: "Rows skipped", tone: "blue" },
}

export const problemFilters = [
  ["all", "All problems"],
  ["failed", "Failed"],
  ["unreadable", "Unreadable"],
  ["empty", "Nothing read"],
  ["partial", "Rows skipped"],
] as const

export const formatName: Record<string, string> = { hysabKytab: "Hysab Kitab / Kharcha", mapped: "Other CSV (column mapper)" }
export const stepName: Record<string, string> = { read: "reading", map: "matching columns", backup: "safety backup", import: "saving" }

export const issueFormat = (m: Pick<ImportIssue, "format">) => (m.format && formatName[m.format]) || "Not recognised"
export const issueStep = (m: Pick<ImportIssue, "step">) => stepName[m.step] || m.step

/** Today's facts line: rows · column names row · read · unreadable · unpaired. */
export function issueFacts(m: ImportIssue) {
  const n = (x?: number) => Number(x || 0).toLocaleString()
  return [
    `${n(m.rows)} rows`,
    (m.headerRow ?? -1) >= 0 ? `column names on row ${(m.headerRow ?? 0) + 1}` : "no column names found",
    `${n(m.records)} read`,
    m.unreadable ? `${n(m.unreadable)} unreadable` : "",
    m.unpaired ? `${n(m.unpaired)} unpaired transfers` : "",
  ].filter(Boolean)
}

/** What search looks at, as today. */
export const issueSearchText = (m: ImportIssue) =>
  `${(m.header || []).join(" ")} ${(m.sheets || []).join(" ")} ${m.reason ?? ""} ${m.appVersion ?? ""} ${m.extension ?? ""}`.toLowerCase()

export const filesFor = (files: ImportFile[], issueId: string) => files.filter((f) => f.issueId && f.issueId === issueId)

/** Files whose report isn't in the list (deleted, or never arrived). */
export function orphanFiles(files: ImportFile[], issues: ImportIssue[]) {
  const ids = new Set(issues.map((m) => m.id))
  return files.filter((f) => !ids.has(f.issueId || ""))
}

export const fileName = (f: ImportFile) => f.name || `${f.id}.${f.extension || "bin"}`

// ── Our apps ──

export const LANGS: [Lang, string][] = [
  ["ur", "Urdu"],
  ["hi", "Hindi"],
  ["ne", "Nepali"],
  ["bn", "Bengali"],
]

export const localText = (v: Localised | undefined, lang: Lang = "en") =>
  (typeof v === "string" ? (lang === "en" ? v : "") : v?.[lang]) || ""

export const sortApps = (apps: PromotedApp[]) =>
  [...apps].sort(
    (a, b) => (a.order || 0) - (b.order || 0) || localText(a.name).localeCompare(localText(b.name)),
  )

/** config/logos.hidden from what was typed: lower case, no repeats. */
export const parseLogoKeys = (s: string) => [
  ...new Set(
    s
      .split(/[\s,]+/)
      .map((k) => k.trim().toLowerCase())
      .filter(Boolean),
  ),
]

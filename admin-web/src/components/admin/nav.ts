import {
  BanIcon,
  ChartLineIcon,
  FileWarningIcon,
  InboxIcon,
  LandmarkIcon,
  LayoutDashboardIcon,
  LayoutGridIcon,
  PaperclipIcon,
  type LucideIcon,
} from "lucide-react"

export type PageId = "overview" | "feedback" | "imports" | "files" | "insights" | "apps" | "logos" | "blocked"

export interface NavItem {
  id: PageId
  label: string
  href: string
  icon: LucideIcon
  group: "top" | "Inbox" | "App"
}

export const NAV: NavItem[] = [
  { id: "overview", label: "Overview", href: "/", icon: LayoutDashboardIcon, group: "top" },
  { id: "feedback", label: "Feedback", href: "/feedback/", icon: InboxIcon, group: "Inbox" },
  { id: "imports", label: "Import issues", href: "/imports/", icon: FileWarningIcon, group: "Inbox" },
  { id: "files", label: "Sent files", href: "/files/", icon: PaperclipIcon, group: "Inbox" },
  { id: "insights", label: "Insights", href: "/insights/", icon: ChartLineIcon, group: "App" },
  { id: "apps", label: "Our apps", href: "/apps/", icon: LayoutGridIcon, group: "App" },
  { id: "logos", label: "Bank logos", href: "/logos/", icon: LandmarkIcon, group: "App" },
  { id: "blocked", label: "Blocked senders", href: "/blocked/", icon: BanIcon, group: "App" },
]

export function pageFromPath(path: string): PageId {
  const seg = path.replace(/^\/+|\/+$/g, "").split("/")[0]
  return (NAV.find((n) => n.href.replace(/\//g, "") === seg)?.id ?? "overview") as PageId
}

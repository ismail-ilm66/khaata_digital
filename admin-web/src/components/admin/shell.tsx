"use client"

import * as React from "react"
import Link from "next/link"
import { usePathname, useRouter } from "next/navigation"
import { useTheme } from "next-themes"
import {
  ChevronRightIcon,
  ChevronsUpDownIcon,
  LogOutIcon,
  MonitorIcon,
  MoonIcon,
  SearchIcon,
  SunIcon,
} from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { NotAdminScreen, SignInScreen, SplashScreen } from "@/components/admin/auth-screens"
import { Avatar, Count, Dot, Logo } from "@/components/admin/bits"
import { CommandPalette } from "@/components/admin/command-palette"
import { useInsights } from "@/components/admin/insights-provider"
import { NAV, pageFromPath, type NavItem } from "@/components/admin/nav"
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
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarInset,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarProvider,
  SidebarTrigger,
  useSidebar,
} from "@/components/ui/sidebar"
import { Skeleton } from "@/components/ui/skeleton"
import { DEMO } from "@/lib/backend"
import { isPendingFeedback, isPendingIssue } from "@/lib/feedback"
import { initials } from "@/lib/feedback"
import { cn } from "@/lib/utils"

const PaletteContext = React.createContext<(open: boolean) => void>(() => {})
export const useOpenPalette = () => React.useContext(PaletteContext)

/** Signed out, not an admin, or the app: decided here, for every page. */
export function AdminShell({ children }: { children: React.ReactNode }) {
  const { backend, auth, notAdmin } = useAdmin()
  if (!backend || auth.status === "loading") return <SplashScreen />
  if (auth.status === "signedOut") return <SignInScreen />
  if (notAdmin) return <NotAdminScreen />
  return <AppFrame>{children}</AppFrame>
}

function AppFrame({ children }: { children: React.ReactNode }) {
  const [paletteOpen, setPaletteOpen] = React.useState(false)
  React.useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key.toLowerCase() === "k" && (e.metaKey || e.ctrlKey)) {
        e.preventDefault()
        setPaletteOpen((o) => !o)
      }
    }
    window.addEventListener("keydown", onKey)
    return () => window.removeEventListener("keydown", onKey)
  }, [])
  return (
    <PaletteContext.Provider value={setPaletteOpen}>
      <SidebarProvider style={{ "--sidebar-width": "15.25rem" } as React.CSSProperties}>
        <AppSidebar />
        <SidebarInset className="min-w-0 md:h-[calc(100svh-16px)] md:overflow-hidden md:border md:shadow-none md:peer-data-[variant=inset]:rounded-[14px]">
          {children}
        </SidebarInset>
        <CommandPalette open={paletteOpen} onOpenChange={setPaletteOpen} />
      </SidebarProvider>
    </PaletteContext.Provider>
  )
}

function useCounts() {
  const { feedback, importIssues, importFiles, blocked } = useAdmin()
  const n = <T,>(l: { status: string; data: T[] }, f?: (x: T) => boolean) =>
    l.status === "loading" ? null : f ? l.data.filter(f).length : l.data.length
  return {
    feedback: n(feedback, isPendingFeedback),
    imports: n(importIssues, isPendingIssue),
    files: n(importFiles),
    blocked: n(blocked),
  } as Partial<Record<NavItem["id"], number | null>>
}

function AppSidebar() {
  const pathname = usePathname()
  const active = pageFromPath(pathname)
  const counts = useCounts()
  const { setOpenMobile } = useSidebar()
  const groups: NavItem["group"][] = ["top", "Inbox", "App"]
  return (
    <Sidebar variant="inset" collapsible="offcanvas">
      <SidebarHeader className="px-2 pt-1.5 pb-2">
        <div className="flex items-center gap-2.5 px-2 py-1.5">
          <Logo />
          <div className="min-w-0 flex-1 leading-tight">
            <b className="block text-sm">Kharcha</b>
            <span className="text-xs text-muted-foreground">Admin{DEMO ? " · demo data" : ""}</span>
          </div>
        </div>
      </SidebarHeader>
      <SidebarContent>
        {groups.map((g) => (
          <SidebarGroup key={g} className={cn("py-0", g === "top" ? "pt-1" : "pt-2")}>
            {g !== "top" && <SidebarGroupLabel className="h-7 text-xs font-semibold text-muted-foreground">{g}</SidebarGroupLabel>}
            <SidebarMenu className="gap-0.5">
              {NAV.filter((n) => n.group === g).map((n) => {
                const count = counts[n.id]
                const Icon = n.icon
                const on = active === n.id
                return (
                  <SidebarMenuItem key={n.id}>
                    <SidebarMenuButton
                      asChild
                      isActive={on}
                      className={cn(
                        "h-[34px] gap-2.5 border border-transparent px-2.5 text-[13.5px] font-semibold text-muted-foreground [&_svg]:text-muted-foreground",
                        "data-[active=true]:border-border data-[active=true]:bg-card data-[active=true]:font-semibold data-[active=true]:text-foreground data-[active=true]:shadow-sm data-[active=true]:[&_svg]:text-foreground",
                      )}
                    >
                      <Link href={n.href} onClick={() => setOpenMobile(false)}>
                        <Icon />
                        <span className="flex-1">{n.label}</span>
                        {count === null ? (
                          <Skeleton className="h-3.5 w-[18px]" />
                        ) : count ? (
                          <Count value={count} hot={n.id === "feedback"} />
                        ) : null}
                      </Link>
                    </SidebarMenuButton>
                  </SidebarMenuItem>
                )
              })}
            </SidebarMenu>
          </SidebarGroup>
        ))}
      </SidebarContent>
      <SidebarFooter className="gap-2 px-2 pb-2">
        <GaPill />
        <UserMenu />
      </SidebarFooter>
    </Sidebar>
  )
}

function GaPill() {
  const { connected, minutesLeft, ended, connect, connecting } = useInsights()
  const router = useRouter()
  return (
    <button
      type="button"
      onClick={() => (connected ? router.push("/insights/") : connect())}
      className="flex w-full items-center gap-2 rounded-[10px] border bg-card p-2.5 text-left text-[12.5px] shadow-sm transition-colors hover:bg-accent"
      title={connected ? "Open Insights" : "Connect Google Analytics"}
    >
      <Dot tone={connected ? "green" : "hollow"} />
      <span className="min-w-0 flex-1 leading-snug">
        <b className="block text-[12.5px] font-bold">Google Analytics</b>
        <span className="text-muted-foreground">
          {connecting
            ? "Waiting for Google…"
            : connected
              ? `Connected · ${minutesLeft} min left`
              : ended
                ? "Connection ended · Reconnect"
                : "Not connected · Connect"}
        </span>
      </span>
    </button>
  )
}

function UserMenu() {
  const { auth, signOut } = useAdmin()
  const { theme, setTheme } = useTheme()
  const email = auth.user?.email || ""
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <button
          type="button"
          className="flex w-full items-center gap-2.5 rounded-lg p-2 text-left outline-none hover:bg-sidebar-accent focus-visible:ring-2 focus-visible:ring-ring"
        >
          <Avatar brand text={initials(email) || "AD"} />
          <span className="min-w-0 flex-1 leading-tight">
            <b className="block truncate text-[13px]">{auth.user?.name || "Admin"}</b>
            <span className="block truncate text-xs text-muted-foreground">{email}</span>
          </span>
          <ChevronsUpDownIcon className="size-4 text-muted-foreground" />
        </button>
      </DropdownMenuTrigger>
      <DropdownMenuContent side="top" align="start" className="w-[--radix-dropdown-menu-trigger-width] min-w-56">
        <DropdownMenuLabel className="truncate font-normal text-muted-foreground">{email}</DropdownMenuLabel>
        <DropdownMenuSeparator />
        <DropdownMenuLabel className="text-xs text-muted-foreground">Theme</DropdownMenuLabel>
        <DropdownMenuRadioGroup value={theme ?? "system"} onValueChange={setTheme}>
          <DropdownMenuRadioItem value="light">
            <SunIcon />
            Light
          </DropdownMenuRadioItem>
          <DropdownMenuRadioItem value="dark">
            <MoonIcon />
            Dark
          </DropdownMenuRadioItem>
          <DropdownMenuRadioItem value="system">
            <MonitorIcon />
            System
          </DropdownMenuRadioItem>
        </DropdownMenuRadioGroup>
        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" onSelect={() => void signOut()}>
          <LogOutIcon />
          Sign out
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

export interface Crumb {
  label: string
  href?: string
}

/** A page: the top bar (crumbs, its own controls, search) and its scrolling body. */
export function PageFrame({
  crumbs,
  right,
  children,
  padded = true,
  mobileCount,
}: {
  crumbs: Crumb[]
  right?: React.ReactNode
  children: React.ReactNode
  padded?: boolean
  mobileCount?: number | null
}) {
  const openPalette = useOpenPalette()
  const { auth } = useAdmin()
  const last = crumbs[crumbs.length - 1]
  return (
    <>
      <header className="sticky top-0 z-20 flex h-14 shrink-0 items-center gap-2 border-b bg-background px-3 md:h-[52px] md:px-4">
        <SidebarTrigger className="text-muted-foreground" />
        <span aria-hidden className="mx-1 hidden h-5 w-px bg-border md:block" />
        <nav aria-label="Breadcrumb" className="hidden min-w-0 items-center gap-2 text-[13.5px] text-muted-foreground md:flex">
          {crumbs.map((c, i) => (
            <React.Fragment key={i}>
              {i > 0 && <ChevronRightIcon className="size-3.5 shrink-0" />}
              {c.href && i < crumbs.length - 1 ? (
                <Link href={c.href} className="truncate hover:text-foreground">
                  {c.label}
                </Link>
              ) : (
                <span className={cn("truncate", i === crumbs.length - 1 && "font-semibold text-foreground")}>{c.label}</span>
              )}
            </React.Fragment>
          ))}
        </nav>
        <b className="truncate text-base md:hidden">{last?.label}</b>
        {mobileCount ? <Count value={mobileCount} hot className="md:hidden" /> : null}
        <span className="flex-1" />
        {right}
        <button
          type="button"
          onClick={() => openPalette(true)}
          className="hidden h-8 w-60 items-center gap-2 rounded-lg border bg-card px-2.5 text-[13.5px] text-muted-foreground shadow-sm hover:bg-accent md:flex"
        >
          <SearchIcon className="size-3.5" />
          <span className="flex-1 text-left">Search</span>
          <Kbd className="border bg-muted font-mono text-[11px]">⌘K</Kbd>
        </button>
        <button
          type="button"
          onClick={() => openPalette(true)}
          aria-label="Search"
          className="grid size-8 place-items-center rounded-lg text-muted-foreground hover:bg-accent md:hidden"
        >
          <SearchIcon className="size-4" />
        </button>
        <span className="md:hidden">
          <Avatar brand size="sm" text={initials(auth.user?.email) || "AD"} />
        </span>
      </header>
      <div className={cn("min-h-0 flex-1 md:overflow-y-auto", padded && "px-3 pt-4 pb-8 md:px-7 md:pt-6")}>{children}</div>
    </>
  )
}

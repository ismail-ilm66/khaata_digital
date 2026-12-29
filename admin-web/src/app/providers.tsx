"use client"

import * as React from "react"
import { ThemeProvider, useTheme } from "next-themes"

import { AdminProvider } from "@/components/admin/admin-provider"
import { ConfirmProvider } from "@/components/admin/confirm"
import { InsightsProvider } from "@/components/admin/insights-provider"
import { AdminShell } from "@/components/admin/shell"
import { Toaster } from "@/components/ui/sonner"
import { TooltipProvider } from "@/components/ui/tooltip"
import { DEMO } from "@/lib/backend"

/** Demo builds only: ?theme=dark|light, for screenshots. */
function DemoTheme() {
  const { setTheme } = useTheme()
  React.useEffect(() => {
    const t = new URLSearchParams(window.location.search).get("theme")
    if (t === "dark" || t === "light") setTheme(t)
  }, [setTheme])
  return null
}

export function Providers({ children }: { children: React.ReactNode }) {
  return (
    <ThemeProvider attribute="class" defaultTheme="system" enableSystem disableTransitionOnChange>
      {DEMO && <DemoTheme />}
      <TooltipProvider delayDuration={300}>
        <AdminProvider>
          <InsightsProvider>
            <ConfirmProvider>
              <AdminShell>{children}</AdminShell>
            </ConfirmProvider>
          </InsightsProvider>
        </AdminProvider>
        <Toaster position="bottom-right" closeButton />
      </TooltipProvider>
    </ThemeProvider>
  )
}

"use client"

import * as React from "react"
import { toast } from "sonner"

import {
  AlertDialog,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog"
import { Button } from "@/components/ui/button"
import { errorText, toAdminError } from "@/lib/types"

interface ConfirmOptions {
  title: string
  description: React.ReactNode
  action: string
  /** Red, for anything that can't be undone. Default true. */
  destructive?: boolean
}

type Ask = (o: ConfirmOptions) => Promise<boolean>

const ConfirmContext = React.createContext<Ask | null>(null)

/** await confirm({...}) → true when the person pressed the action. */
export function useConfirm(): Ask {
  const ctx = React.useContext(ConfirmContext)
  if (!ctx) throw new Error("useConfirm must be used inside ConfirmProvider")
  return ctx
}

export function ConfirmProvider({ children }: { children: React.ReactNode }) {
  const [open, setOpen] = React.useState(false)
  const [opts, setOpts] = React.useState<ConfirmOptions | null>(null)
  const resolver = React.useRef<((v: boolean) => void) | null>(null)

  const ask = React.useCallback<Ask>((o) => {
    resolver.current?.(false)
    setOpts(o)
    setOpen(true)
    return new Promise<boolean>((resolve) => {
      resolver.current = resolve
    })
  }, [])

  const settle = (v: boolean) => {
    resolver.current?.(v)
    resolver.current = null
    setOpen(false)
  }

  return (
    <ConfirmContext.Provider value={ask}>
      {children}
      <AlertDialog open={open} onOpenChange={(o) => !o && settle(false)}>
        <AlertDialogContent className="sm:max-w-[440px]">
          <AlertDialogHeader>
            <AlertDialogTitle className="text-[17px] font-bold">{opts?.title}</AlertDialogTitle>
            <AlertDialogDescription className="text-sm">{opts?.description}</AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <Button variant={opts?.destructive === false ? "default" : "danger"} onClick={() => settle(true)} autoFocus>
              {opts?.action}
            </Button>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </ConfirmContext.Provider>
  )
}

interface RunOptions {
  /** Toast title on success; none for no toast. */
  success?: string
  description?: string
  /** "Couldn't …" title on failure. */
  failure: string
  undo?: () => Promise<unknown>
}

/** Runs a write, then says how it went in a toast. Resolves true on success. */
export async function run(fn: () => Promise<unknown>, o: RunOptions): Promise<boolean> {
  try {
    await fn()
    if (o.success) {
      toast.success(o.success, {
        description: o.description,
        action: o.undo
          ? {
              label: "Undo",
              onClick: () => {
                o.undo?.().catch((e) => toast.error("Couldn't undo", { description: errorText(toAdminError(e)) }))
              },
            }
          : undefined,
      })
    }
    return true
  } catch (e) {
    toast.error(o.failure, { description: errorText(toAdminError(e)) })
    return false
  }
}

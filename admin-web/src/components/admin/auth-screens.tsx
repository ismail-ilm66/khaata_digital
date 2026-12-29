"use client"

import { Loader2Icon, ShieldXIcon } from "lucide-react"

import { useAdmin } from "@/components/admin/admin-provider"
import { Logo } from "@/components/admin/bits"
import { Button } from "@/components/ui/button"
import { Skeleton } from "@/components/ui/skeleton"

export function GoogleMark() {
  return (
    <svg width="16" height="16" viewBox="0 0 48 48" aria-hidden>
      <path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.4-.4-3.5z" />
      <path fill="#FF3D00" d="m6.3 14.7 6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z" />
      <path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.2 35.1 26.7 36 24 36c-5.2 0-9.6-3.3-11.3-7.9l-6.5 5C9.5 39.6 16.2 44 24 44z" />
      <path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.2 4.2-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.4-.4-3.5z" />
    </svg>
  )
}

function Centered({ children }: { children: React.ReactNode }) {
  return (
    <div className="grid min-h-svh place-items-center bg-paper p-4">
      <div className="w-full max-w-[400px] rounded-xl border bg-card px-8 pt-8 pb-7 text-center shadow-lg">{children}</div>
    </div>
  )
}

export function SplashScreen() {
  return (
    <div className="grid min-h-svh place-items-center bg-paper" aria-busy="true" aria-label="Loading">
      <div className="grid justify-items-center gap-4">
        <Logo className="size-11 rounded-xl text-[22px]" />
        <Skeleton className="h-3 w-28" />
      </div>
    </div>
  )
}

export function SignInScreen() {
  const { signIn, signInError, signingIn } = useAdmin()
  return (
    <Centered>
      <Logo className="mx-auto mb-4 size-11 rounded-xl text-[22px]" />
      <h1 className="text-xl font-bold tracking-[-0.4px]">Kharcha admin</h1>
      <p className="mt-1.5 mb-[22px] text-[13.5px] text-muted-foreground">
        For Kharcha&apos;s team. Sign in with the Google account that&apos;s allowed to read feedback.
      </p>
      <Button variant="outline" className="h-10 w-full" onClick={signIn} disabled={signingIn}>
        {signingIn ? <Loader2Icon className="animate-spin" /> : <GoogleMark />}
        {signingIn ? "Waiting for Google…" : "Continue with Google"}
      </Button>
      {signInError && <p className="mt-3 text-sm text-destructive">{signInError}</p>}
      <p className="mt-[18px] text-xs text-muted-foreground">Admins are listed in firestore.rules. Nothing here is shown to other accounts.</p>
    </Centered>
  )
}

export function NotAdminScreen() {
  const { auth, switchAccount, signOut, signingIn, signInError } = useAdmin()
  return (
    <Centered>
      <div className="mx-auto mb-3 grid size-11 place-items-center rounded-xl bg-destructive-soft text-destructive">
        <ShieldXIcon className="size-5" />
      </div>
      <h1 className="text-[15.5px] font-bold">This account isn&apos;t an admin</h1>
      <p className="mt-1.5 text-[13.5px] text-muted-foreground">
        <b className="font-semibold text-foreground break-all">{auth.user?.email}</b> signed in, but isn&apos;t one of the admins in firestore.rules, so
        Firestore refuses to show feedback.
      </p>
      <div className="mt-5 grid gap-2">
        <Button className="h-10 w-full" onClick={switchAccount} disabled={signingIn}>
          {signingIn ? <Loader2Icon className="animate-spin" /> : null}
          Use another account
        </Button>
        <Button variant="ghost" className="w-full" onClick={signOut}>
          Sign out
        </Button>
      </div>
      {signInError && <p className="mt-3 text-sm text-destructive">{signInError}</p>}
    </Centered>
  )
}

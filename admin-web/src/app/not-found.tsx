import Link from "next/link"

export default function NotFound() {
  return (
    <div className="grid min-h-[60svh] place-items-center p-6 text-center">
      <div>
        <h1 className="text-xl font-bold">Nothing here</h1>
        <p className="mt-1 text-sm text-muted-foreground">This page doesn&apos;t exist.</p>
        <Link href="/" className="mt-4 inline-block text-sm font-semibold text-primary hover:underline">
          Back to the overview
        </Link>
      </div>
    </div>
  )
}

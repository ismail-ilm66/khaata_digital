"use client"

import type { AdminBackend } from "./types"

/**
 * True only in a build or dev server started with NEXT_PUBLIC_ADMIN_DEMO=1.
 * Next inlines the value at build time, so in a normal build this is
 * `false` and the demo module (and its fixtures) is never bundled.
 */
export const DEMO = process.env.NEXT_PUBLIC_ADMIN_DEMO === "1"

let backend: Promise<AdminBackend> | null = null

/** The one backend for this page, created on first use. */
export function loadBackend(): Promise<AdminBackend> {
  if (!backend) {
    backend = DEMO
      ? import("./demo").then((m) => m.createDemoBackend())
      : import("./firebase").then((m) => m.createFirebaseBackend())
  }
  return backend
}

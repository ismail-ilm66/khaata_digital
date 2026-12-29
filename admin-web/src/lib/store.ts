"use client"

import * as React from "react"

/**
 * A tiny module-level store: list filters and reply drafts outlive the
 * page that shows them (open a conversation, come back, the filters and
 * a half-written reply are still there).
 */
export function createStore<T>(initial: T) {
  let state = initial
  const subs = new Set<() => void>()
  const get = () => state
  const set = (next: Partial<T> | ((s: T) => Partial<T>)) => {
    const patch = typeof next === "function" ? next(state) : next
    state = { ...state, ...patch }
    subs.forEach((f) => f())
  }
  const subscribe = (f: () => void) => {
    subs.add(f)
    return () => subs.delete(f)
  }
  const reset = () => set(initial)
  function useStore(): [T, typeof set] {
    const s = React.useSyncExternalStore(subscribe, get, () => initial)
    return [s, set]
  }
  return { get, set, reset, useStore }
}

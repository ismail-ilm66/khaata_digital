"use client"

import * as React from "react"

/** Typing in a field, or a dialog/menu is open: single keys aren't shortcuts then. */
export function isTyping(e: KeyboardEvent) {
  const t = e.target as HTMLElement | null
  if (!t) return false
  if (t.isContentEditable) return true
  const tag = t.tagName
  if (tag === "TEXTAREA" || tag === "SELECT") return true
  if (tag === "INPUT") {
    const type = (t as HTMLInputElement).type
    return !["checkbox", "radio", "button", "submit"].includes(type)
  }
  return false
}

const overlayOpen = () => !!document.querySelector('[role="dialog"][data-state="open"], [role="menu"][data-state="open"], [role="alertdialog"][data-state="open"]')

/**
 * Single-key shortcuts (J, K, E, /, Enter…), ignored while typing, with a
 * modifier held, or while a dialog or menu is open.
 */
export function useHotkeys(map: Record<string, (e: KeyboardEvent) => void>, enabled = true) {
  const ref = React.useRef(map)
  React.useEffect(() => {
    ref.current = map
  })
  React.useEffect(() => {
    if (!enabled) return
    const onKey = (e: KeyboardEvent) => {
      if (e.metaKey || e.ctrlKey || e.altKey || isTyping(e) || overlayOpen()) return
      const key = e.key.length === 1 ? e.key.toLowerCase() : e.key
      const fn = ref.current[key]
      if (fn) {
        e.preventDefault()
        fn(e)
      }
    }
    window.addEventListener("keydown", onKey)
    return () => window.removeEventListener("keydown", onKey)
  }, [enabled])
}

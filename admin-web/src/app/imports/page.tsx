import { Suspense } from "react"

import { ImportsRoute } from "@/features/imports/imports"

export default function Page() {
  return (
    <Suspense>
      <ImportsRoute />
    </Suspense>
  )
}

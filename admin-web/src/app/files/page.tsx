import { Suspense } from "react"

import { SentFiles } from "@/features/files/files"

export default function Page() {
  return (
    <Suspense>
      <SentFiles />
    </Suspense>
  )
}

import { Suspense } from "react"

import { FeedbackRoute } from "@/features/feedback/route"

export default function Page() {
  return (
    <Suspense>
      <FeedbackRoute />
    </Suspense>
  )
}

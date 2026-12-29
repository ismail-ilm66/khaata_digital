"use client"

import * as React from "react"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import {
  ArrowLeftIcon,
  BanIcon,
  CheckIcon,
  ChevronDownIcon,
  ChevronUpIcon,
  CopyIcon,
  CornerDownLeftIcon,
  EllipsisIcon,
  EyeIcon,
  EyeOffIcon,
  InfoIcon,
  Loader2Icon,
  MailIcon,
  MessageCircleIcon,
  PanelRightIcon,
  RotateCcwIcon,
  SearchXIcon,
  SendHorizontalIcon,
  Trash2Icon,
  TriangleAlertIcon,
  UserCheckIcon,
  XIcon,
} from "lucide-react"

import { useAdmin, useBackend } from "@/components/admin/admin-provider"
import { Avatar, EmptyState, ErrorState, KindBadge, Pill, StatusLabel } from "@/components/admin/bits"
import { PageFrame } from "@/components/admin/shell"
import { Button } from "@/components/ui/button"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu"
import { Kbd } from "@/components/ui/kbd"
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet"
import { Skeleton } from "@/components/ui/skeleton"
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip"
import { useHotkeys } from "@/hooks/use-hotkeys"
import {
  defaultResolution,
  initials,
  isSeen,
  isWaiting,
  MAX_REPLY,
  OLD_VERSION_NOTE,
  replyLink,
  resolutionAction,
  resolutionName,
  resolutionsFor,
} from "@/lib/feedback"
import { ago, countryName, dateTime, dayHeading, languageName, plural, timeOnly } from "@/lib/format"
import { createStore } from "@/lib/store"
import { errorText, toAdminError, type AdminError, type Feedback, type Message } from "@/lib/types"
import { cn } from "@/lib/utils"
import { useFeedbackActions } from "./actions"
import { conversationHref } from "./feedback-list"
import { useFeedbackList } from "./list-state"

/** Reply drafts, per conversation: they survive live updates and leaving the page. */
const drafts = createStore<Record<string, string>>({})

function copy(text: string, what: string) {
  navigator.clipboard?.writeText(text).then(
    () => toast.success(`${what} copied`),
    () => toast.error(`Couldn't copy the ${what.toLowerCase()}`),
  )
}

/** One conversation's messages, only while it's open. */
function useThread(id: string) {
  const backend = useBackend()
  const [state, setState] = React.useState<{ id: string; messages: Message[] | null; error?: AdminError } | null>(null)
  const [retry, setRetry] = React.useState(0)
  React.useEffect(
    () =>
      backend.watchThread(
        id,
        (messages) => setState({ id, messages }),
        (error) => setState({ id, messages: [], error }),
      ),
    [backend, id, retry],
  )
  const mine = state?.id === id ? state : null
  return { messages: mine?.messages ?? null, error: mine?.error, retry: () => setRetry((r) => r + 1) }
}

export function Conversation({ id }: { id: string }) {
  const router = useRouter()
  const { feedback, retry } = useAdmin()
  const { rows } = useFeedbackList()
  const m = feedback.data.find((x) => x.id === id)
  const index = rows.findIndex((x) => x.id === id)
  const goTo = (d: number) => {
    const next = rows[index + d]
    if (next) router.push(conversationHref(next.id))
  }

  const right =
    index >= 0 ? (
      <div className="hidden items-center gap-1 md:flex">
        <span className="mr-1 text-xs text-muted-foreground tabular">
          {index + 1} of {rows.length}
        </span>
        <Button variant="ghost" size="icon-xs" aria-label="Previous conversation (K)" disabled={index <= 0} onClick={() => goTo(-1)}>
          <ChevronUpIcon />
        </Button>
        <Button variant="ghost" size="icon-xs" aria-label="Next conversation (J)" disabled={index >= rows.length - 1} onClick={() => goTo(1)}>
          <ChevronDownIcon />
        </Button>
        <span className="mx-1.5 h-6 w-px bg-border" />
      </div>
    ) : null

  let body: React.ReactNode
  if (feedback.status === "loading") body = <ConversationSkeleton />
  else if (feedback.status === "error" && !m)
    body = <ErrorState className="py-24" title="Couldn't load feedback" error={feedback.error!} onRetry={() => retry("feedback")} />
  else if (!m)
    body = (
      <EmptyState
        className="py-24"
        icon={SearchXIcon}
        title="This conversation isn't here"
        action={
          <Button variant="outline" size="sm" asChild>
            <Link href="/feedback/">Back to Feedback</Link>
          </Button>
        }
      >
        It may have been deleted, or it&apos;s older than the newest 1000 messages.
      </EmptyState>
    )
  else body = <ConversationBody key={m.id} m={m} goTo={goTo} />

  return (
    <PageFrame crumbs={[{ label: "Feedback", href: "/feedback/" }, { label: m ? (m.contact || "Anonymous").slice(0, 40) : id.length > 12 ? `${id.slice(0, 10)}…` : id }]} right={right} padded={false}>
      {body}
    </PageFrame>
  )
}

function ConversationSkeleton() {
  return (
    <div className="grid h-full md:grid-cols-[minmax(0,1fr)_320px]" aria-busy="true">
      <div className="space-y-6 p-7">
        <div className="flex gap-2">
          <Skeleton className="h-[22px] w-20" />
          <Skeleton className="h-[22px] w-28" />
        </div>
        <div className="flex items-center gap-3">
          <Skeleton className="size-8 rounded-full" />
          <div className="space-y-2">
            <Skeleton className="h-4 w-48" />
            <Skeleton className="h-3 w-72" />
          </div>
        </div>
        <Skeleton className="h-16 w-2/3 rounded-2xl" />
        <Skeleton className="ml-auto h-12 w-1/2 rounded-2xl" />
      </div>
      <div className="hidden space-y-4 border-l p-5 md:block">
        {Array.from({ length: 8 }, (_, i) => (
          <Skeleton key={i} className="h-3.5 w-full" />
        ))}
      </div>
    </div>
  )
}

function ConversationBody({ m, goTo }: { m: Feedback; goTo: (d: number) => void }) {
  const router = useRouter()
  const { auth } = useAdmin()
  const a = useFeedbackActions()
  const thread = useThread(m.id)
  const [detailsOpen, setDetailsOpen] = React.useState(false)
  const replyRef = React.useRef<HTMLTextAreaElement>(null)
  const waiting = isWaiting(m)
  const blocked = a.isBlocked(m)
  const me = initials(auth.user?.email) || "AD"

  const toggleDone = () => (m.done ? a.reopen(m) : a.resolve(m, defaultResolution(m)))
  const remove = async () => {
    if (await a.remove(m, thread.messages?.length ?? (m.userCount || 0) + (m.teamCount || 0))) router.push("/feedback/")
  }

  useHotkeys({
    j: () => goTo(1),
    k: () => goTo(-1),
    e: () => void toggleDone(),
    r: () => replyRef.current?.focus(),
    Escape: () => router.push("/feedback/"),
  })

  const details = <Details m={m} blocked={blocked} />

  return (
    <div className="grid md:h-full xl:grid-cols-[minmax(0,1fr)_320px]">
      <div className="flex min-h-0 min-w-0 flex-col max-md:min-h-[calc(100svh-56px)]">
        {/* Status and actions */}
        <div className="border-b px-4 pt-4 pb-4 md:px-7 md:pt-5">
          <div className="mb-3.5 flex flex-wrap items-center gap-2">
            <Button variant="ghost" size="icon-sm" className="-ml-1.5 md:hidden" asChild>
              <Link href="/feedback/" aria-label="Back to Feedback">
                <ArrowLeftIcon />
              </Link>
            </Button>
            <KindBadge kind={m.kind} />
            {waiting && (
              <Pill className="bg-destructive text-white dark:text-[#1a0b08]">
                <CornerDownLeftIcon />
                Waiting for you
              </Pill>
            )}
            {!waiting && <StatusPill m={m} />}
            {m.done && <Pill tone="green">Done · {resolutionName[m.resolution || ""] || "Done"}</Pill>}
            {blocked && (
              <Pill tone="red">
                <BanIcon />
                Blocked
              </Pill>
            )}
            {waiting && m.lastUserAt ? <span className="text-[13px] text-muted-foreground">They replied {ago(m.lastUserAt)}</span> : null}
            <span className="flex-1" />
            <div className="flex flex-wrap items-center gap-2">
              {!isSeen(m) ? (
                <Button variant="outline" size="sm" onClick={() => a.markSeen(m)}>
                  <EyeIcon />
                  Mark seen
                </Button>
              ) : m.status === "seen" ? (
                <Button variant="outline" size="sm" onClick={() => a.markUnseen(m)}>
                  <EyeOffIcon />
                  Mark unseen
                </Button>
              ) : null}
              <ResolveButton m={m} />
              <DropdownMenu>
                <DropdownMenuTrigger asChild>
                  <Button variant="outline" size="icon-sm" aria-label="More">
                    <EllipsisIcon />
                  </Button>
                </DropdownMenuTrigger>
                <DropdownMenuContent align="end" className="min-w-52">
                  <DropdownMenuItem onSelect={() => setDetailsOpen(true)} className="xl:hidden">
                    <InfoIcon />
                    Details
                  </DropdownMenuItem>
                  <DropdownMenuItem onSelect={() => copy(m.id, "Conversation id")}>
                    <CopyIcon />
                    Copy conversation id
                  </DropdownMenuItem>
                  {m.sender && (
                    <>
                      <DropdownMenuSeparator />
                      {blocked ? (
                        <DropdownMenuItem onSelect={() => a.unblock(m.sender!, m.text)}>
                          <UserCheckIcon />
                          Unblock sender
                        </DropdownMenuItem>
                      ) : (
                        <DropdownMenuItem variant="destructive" onSelect={() => a.block(m)}>
                          <BanIcon />
                          Block sender
                        </DropdownMenuItem>
                      )}
                    </>
                  )}
                  <DropdownMenuSeparator />
                  <DropdownMenuItem variant="destructive" onSelect={remove}>
                    <Trash2Icon />
                    Delete conversation
                  </DropdownMenuItem>
                </DropdownMenuContent>
              </DropdownMenu>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <Avatar text={initials(m.contact)} />
            <div className="min-w-0 flex-1">
              <h1 className={cn("truncate text-lg leading-tight font-bold tracking-[-0.3px]", !m.contact && "text-muted-foreground")}>
                {m.contact || "Anonymous"}
              </h1>
              <p className="truncate text-[13.5px] text-muted-foreground">
                {[m.system, m.appVersion, countryName(m.country), `sent ${dateTime(m.createdAt)}`].filter(Boolean).join(" · ")}
              </p>
            </div>
            <Button variant="ghost" size="sm" className="xl:hidden" onClick={() => setDetailsOpen(true)}>
              <PanelRightIcon />
              Details
            </Button>
          </div>
          {!m.sender && (
            <div className="mt-3 flex gap-2.5 rounded-[10px] bg-warning-soft px-3 py-2.5 text-[13px]">
              <TriangleAlertIcon className="mt-0.5 size-4 shrink-0 text-warning" />
              <span>{OLD_VERSION_NOTE}</span>
            </div>
          )}
        </div>

        {/* The conversation */}
        <ThreadView m={m} thread={thread} me={me} onDelete={(msg) => a.deleteReply(m, msg)} />

        {/* Reply */}
        <div className="px-4 pb-4 md:px-7 md:pb-[22px]">
          <Composer m={m} textareaRef={replyRef} />
        </div>
      </div>

      <aside className="hidden min-h-0 overflow-y-auto border-l p-5 xl:block">{details}</aside>
      <Sheet open={detailsOpen} onOpenChange={setDetailsOpen}>
        <SheetContent side="right" className="w-[340px] overflow-y-auto p-5 sm:max-w-[340px]">
          <SheetHeader className="sr-only">
            <SheetTitle>Details</SheetTitle>
            <SheetDescription>About this conversation and its sender</SheetDescription>
          </SheetHeader>
          {details}
        </SheetContent>
      </Sheet>
    </div>
  )
}

function StatusPill({ m }: { m: Feedback }) {
  if (m.status === "replied") return <Pill tone="blue">Replied</Pill>
  if (isSeen(m)) return <Pill>Seen</Pill>
  return <Pill tone="amber">New</Pill>
}

/** Mark fixed (problems) / Mark added (ideas) / Close, or Mark pending once done. */
function ResolveButton({ m }: { m: Feedback }) {
  const a = useFeedbackActions()
  if (m.done) {
    return (
      <Button variant="outline" size="sm" onClick={() => a.reopen(m)}>
        <RotateCcwIcon />
        Mark pending
      </Button>
    )
  }
  const main = defaultResolution(m)
  const others = resolutionsFor(m).filter((r) => r !== main)
  return (
    <div className="flex">
      <Tooltip>
        <TooltipTrigger asChild>
          <Button variant="outline" size="sm" className={cn(others.length && "rounded-r-none")} onClick={() => a.resolve(m, main)}>
            {main === "closed" ? <XIcon /> : <CheckIcon />}
            {resolutionAction[main]}
          </Button>
        </TooltipTrigger>
        <TooltipContent>
          Moves it to Done <Kbd>E</Kbd>
        </TooltipContent>
      </Tooltip>
      {others.length > 0 && (
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <Button variant="outline" size="icon-sm" className="-ml-px rounded-l-none" aria-label="Other ways to close it">
              <ChevronDownIcon />
            </Button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            {others.map((r) => (
              <DropdownMenuItem key={r} onSelect={() => a.resolve(m, r)}>
                {r === "closed" ? <XIcon /> : <CheckIcon />}
                {resolutionAction[r]}
              </DropdownMenuItem>
            ))}
          </DropdownMenuContent>
        </DropdownMenu>
      )}
    </div>
  )
}

function ThreadView({
  m,
  thread,
  me,
  onDelete,
}: {
  m: Feedback
  thread: ReturnType<typeof useThread>
  me: string
  onDelete: (msg: Message) => void
}) {
  const end = React.useRef<HTMLDivElement>(null)
  const all: Message[] = React.useMemo(
    () => [{ id: "__original", from: "user", text: m.text, createdAt: m.createdAt }, ...(thread.messages || [])],
    [m.text, m.createdAt, thread.messages],
  )
  const count = thread.messages?.length ?? 0
  React.useEffect(() => {
    end.current?.scrollIntoView({ block: "end" })
  }, [count])

  let lastDay = ""
  return (
    <div className="min-h-0 flex-1 overflow-y-auto px-4 py-5 md:px-7 md:py-[22px]">
      <div className="grid gap-3.5">
        {all.map((x) => {
          const day = dayHeading(x.createdAt)
          const sep = day !== lastDay
          lastDay = day
          const team = x.from === "team"
          return (
            <React.Fragment key={x.id}>
              {sep && (
                <div className="flex items-center gap-2.5 text-xs font-semibold text-muted-foreground before:h-px before:flex-1 before:bg-border after:h-px after:flex-1 after:bg-border">
                  {day}
                </div>
              )}
              <div className={cn("group flex max-w-[92%] items-end gap-2.5 md:max-w-[78%]", team && "ml-auto flex-row-reverse")}>
                <Avatar size="sm" brand={team} text={team ? me : initials(m.contact)} className="max-sm:hidden" />
                <div className="min-w-0">
                  <div className={cn("mb-1 flex items-center gap-1.5 text-xs text-muted-foreground", team && "justify-end")}>
                    <b className="font-bold text-foreground">{team ? "You" : m.contact || "Them"}</b>
                    <span title={dateTime(x.createdAt)}>{timeOnly(x.createdAt)}</span>
                    {team && (
                      <Button
                        variant="ghost"
                        size="icon-xs"
                        className="text-muted-foreground hover:text-destructive"
                        aria-label="Delete this reply"
                        title="Delete this reply"
                        onClick={() => onDelete(x)}
                      >
                        <Trash2Icon />
                      </Button>
                    )}
                  </div>
                  <div
                    className={cn(
                      "rounded-[14px] px-[13px] py-2.5 text-sm leading-[1.55] break-words whitespace-pre-wrap",
                      team ? "rounded-br-[4px] bg-primary-soft" : "rounded-bl-[4px] bg-muted",
                    )}
                  >
                    {x.text}
                  </div>
                </div>
              </div>
            </React.Fragment>
          )
        })}
        {thread.messages === null && (
          <div className="flex items-center gap-2 text-[13px] text-muted-foreground">
            <Loader2Icon className="size-3.5 animate-spin" />
            Loading the conversation…
          </div>
        )}
        {thread.error && (
          <div className="flex flex-wrap items-center gap-2 rounded-[10px] bg-destructive-soft px-3 py-2.5 text-[13px] text-destructive">
            Couldn&apos;t load the conversation: {errorText(thread.error)}
            <Button size="xs" variant="outline" onClick={thread.retry}>
              Retry
            </Button>
          </div>
        )}
        <div ref={end} />
      </div>
    </div>
  )
}

function Composer({ m, textareaRef }: { m: Feedback; textareaRef: React.RefObject<HTMLTextAreaElement | null> }) {
  const backend = useBackend()
  const [all, setDrafts] = drafts.useStore()
  const draft = all[m.id] || ""
  const [sending, setSending] = React.useState(false)
  const [error, setError] = React.useState("")
  const link = replyLink(m)

  const setDraft = (v: string) => setDrafts((d) => ({ ...d, [m.id]: v }))

  const send = async () => {
    const text = draft.trim()
    if (!text || sending) return
    if (text.length > MAX_REPLY) {
      setError(`A reply can be at most ${MAX_REPLY} characters.`)
      return
    }
    setSending(true)
    setError("")
    try {
      await backend.sendReply(m, text)
      setDrafts({ [m.id]: "" })
      toast.success("Reply sent", { description: m.sender ? "They'll see it under More → Your messages." : "Saved here; this sender's version can't show it." })
    } catch (e) {
      const msg = errorText(toAdminError(e))
      setError(`Couldn't send: ${msg}. Your draft is kept.`)
      toast.error("Couldn't send the reply", { description: `${msg}. Your draft is kept.` })
    } finally {
      setSending(false)
      requestAnimationFrame(() => textareaRef.current?.focus())
    }
  }

  return (
    <div>
      <div className="rounded-xl border border-input bg-card shadow-sm focus-within:border-primary focus-within:ring-3 focus-within:ring-ring">
        <textarea
          ref={textareaRef}
          value={draft}
          onChange={(e) => setDraft(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === "Enter" && (e.metaKey || e.ctrlKey)) {
              e.preventDefault()
              void send()
            }
          }}
          maxLength={MAX_REPLY}
          rows={3}
          disabled={sending}
          placeholder="Write a reply…"
          aria-label="Reply"
          className="block min-h-[74px] w-full resize-none bg-transparent px-3 pt-2.5 text-sm leading-normal outline-none placeholder:text-muted-foreground disabled:opacity-60"
        />
        <div className="flex flex-wrap items-center gap-2 py-2 pr-2 pl-3">
          <span className="min-w-0 flex-1 truncate text-xs text-muted-foreground max-sm:hidden">
            {m.sender ? "Shows in the app under More → Your messages" : "Saved here only: their version can't show replies"}
          </span>
          <span className={cn("text-xs text-muted-foreground tabular", draft.length >= MAX_REPLY && "text-destructive")}>
            {draft.length} / {MAX_REPLY}
          </span>
          <span className="flex-1 sm:hidden" />
          {link && link.type !== "text" && (
            <Button variant="ghost" size="sm" asChild>
              <a href={link.href} target={link.type === "whatsapp" ? "_blank" : undefined} rel="noopener" title={link.contact}>
                {link.type === "email" ? <MailIcon /> : <MessageCircleIcon />}
                <span className="max-sm:hidden">{link.label}</span>
              </a>
            </Button>
          )}
          <Button size="sm" onClick={send} disabled={sending || !draft.trim()}>
            {sending ? <Loader2Icon className="animate-spin" /> : <SendHorizontalIcon className="sm:hidden" />}
            {sending ? "Sending…" : "Send reply"}
            {!sending && <Kbd className="bg-white/20 text-current max-sm:hidden dark:bg-black/15">⌘↵</Kbd>}
          </Button>
        </div>
      </div>
      {error && <p className="mt-2 text-[13px] text-destructive">{error}</p>}
    </div>
  )
}

function Details({ m, blocked }: { m: Feedback; blocked: boolean }) {
  const a = useFeedbackActions()
  const link = replyLink(m)
  const rows: [string, React.ReactNode][] = [
    ["Status", <StatusLabel key="s" m={m} />],
    ["Kind", <KindBadge key="k" kind={m.kind} />],
    ["Received", dateTime(m.createdAt)],
    [
      "Contact",
      m.contact ? (
        <span key="c" className="flex min-w-0 items-center gap-1">
          {link && link.type !== "text" ? (
            <a href={link.href} target={link.type === "whatsapp" ? "_blank" : undefined} rel="noopener" className="truncate text-primary hover:underline" title={link.label}>
              {m.contact}
            </a>
          ) : (
            <span className="truncate">{m.contact}</span>
          )}
          <Button variant="ghost" size="icon-xs" aria-label="Copy contact" onClick={() => copy(m.contact!, "Contact")}>
            <CopyIcon />
          </Button>
        </span>
      ) : (
        <span key="c" className="text-muted-foreground">
          None left
        </span>
      ),
    ],
    ["App version", <span key="v" className="font-mono text-[12.5px]">{m.appVersion || "–"}</span>],
    ["Device", <span key="d" className="truncate" title={m.system}>{m.system || "–"}</span>],
    ["Language", languageName(m.language) || "–"],
    ["Country", countryName(m.country) || "–"],
    [
      "Sender",
      m.sender ? (
        <span key="snd" className="flex min-w-0 items-center gap-1">
          <span className="truncate font-mono text-[12.5px] text-muted-foreground">{m.sender}</span>
          <Button variant="ghost" size="icon-xs" aria-label="Copy sender id" onClick={() => copy(m.sender!, "Sender id")}>
            <CopyIcon />
          </Button>
        </span>
      ) : (
        <span key="snd" className="text-muted-foreground">
          None (1.0.11+19 or older)
        </span>
      ),
    ],
    [
      "Messages",
      [plural(m.userCount || 0, "reply from them", "replies from them"), `${m.teamCount || 0} from you`].join(" · "),
    ],
  ]
  return (
    <div>
      <div className="label-up mb-3">Details</div>
      <dl className="grid grid-cols-[104px_minmax(0,1fr)] items-center gap-x-3 gap-y-3 text-[13.5px]">
        {rows.map(([k, v]) => (
          <React.Fragment key={k}>
            <dt className="text-muted-foreground">{k}</dt>
            <dd className="flex min-w-0 items-center gap-1.5">{v}</dd>
          </React.Fragment>
        ))}
      </dl>
      <hr className="my-5 border-border" />
      <div className="label-up mb-2">Sender</div>
      {m.sender ? (
        blocked ? (
          <>
            <Button variant="outline" size="sm" onClick={() => a.unblock(m.sender!, m.text)}>
              <UserCheckIcon />
              Unblock sender
            </Button>
            <p className="mt-1.5 text-xs text-muted-foreground">
              Blocked: their new messages and replies are refused. <Link href="/blocked/" className="text-primary hover:underline">All blocked senders</Link>
            </p>
          </>
        ) : (
          <>
            <Button variant="ghost" size="sm" className="-ml-2 text-destructive hover:bg-destructive-soft hover:text-destructive" onClick={() => a.block(m)}>
              <BanIcon />
              Block sender
            </Button>
            <p className="mt-1 text-xs text-muted-foreground">Their new messages and replies are refused. You can unblock later.</p>
          </>
        )
      ) : (
        <p className="text-xs text-muted-foreground">Can&apos;t be blocked: versions 1.0.11+19 and older send no sender key.</p>
      )}
    </div>
  )
}

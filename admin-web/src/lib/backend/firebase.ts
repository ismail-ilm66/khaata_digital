"use client"

// The real backend: Firebase JS SDK (modular), browser only. The same
// reads and writes as admin/index.html, field for field.

import { getApp, getApps, initializeApp, type FirebaseApp } from "firebase/app"
import {
  getAuth,
  GoogleAuthProvider,
  onAuthStateChanged,
  reauthenticateWithPopup,
  signInWithPopup,
  signOut,
  type Auth,
} from "firebase/auth"
import {
  addDoc,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  getFirestore,
  increment,
  limit,
  onSnapshot,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
  type DocumentData,
  type Firestore,
  type QueryDocumentSnapshot,
} from "firebase/firestore"

import { toAdminError, type Millis } from "@/lib/types"
import type { AdminBackend, GaToken } from "./types"
import { GA_SCOPE, GA_URL } from "@/lib/ga-config"

// A web app's config is public by design; the rules guard the data.
const config = {
  apiKey: "AIzaSyC1-g7xaM5jtNNxfdjm9MUBeNzHYDaXMj4",
  authDomain: "kharcha-app-82fd3.firebaseapp.com",
  projectId: "kharcha-app-82fd3",
  storageBucket: "kharcha-app-82fd3.firebasestorage.app",
  messagingSenderId: "923780552418",
  appId: "1:923780552418:web:0f3195d336c47a764cb0bb",
}

let instance: { app: FirebaseApp; auth: Auth; db: Firestore } | null = null

/** Initialised once, however many times React mounts. */
function firebase() {
  if (!instance) {
    const app = getApps().length ? getApp() : initializeApp(config)
    instance = { app, auth: getAuth(app), db: getFirestore(app) }
  }
  return instance
}

const TIME_FIELDS = ["createdAt", "seenAt", "lastUserAt", "lastTeamAt"] as const

/** A document as plain data; 'estimate': a reply just sent counts as now. */
function plain<T>(d: QueryDocumentSnapshot<DocumentData>): T {
  const data = d.data({ serverTimestamps: "estimate" })
  const out: Record<string, unknown> = { id: d.id, ...data }
  for (const k of TIME_FIELDS) {
    if (k in data) out[k] = millis(data[k])
  }
  if (!("createdAt" in data)) out.createdAt = null
  return out as T
}

function millis(v: unknown): Millis {
  const t = v as { toMillis?: () => number } | null | undefined
  return typeof t?.toMillis === "function" ? t.toMillis() : null
}

export function createFirebaseBackend(): AdminBackend {
  const { auth, db } = firebase()

  return {
    demo: false,

    onAuth(cb) {
      return onAuthStateChanged(auth, (u) =>
        cb(u ? { email: u.email || "", name: u.displayName || undefined, photoURL: u.photoURL || undefined } : null),
      )
    },
    async signIn() {
      await signInWithPopup(auth, new GoogleAuthProvider())
    },
    async signOut() {
      await signOut(auth)
    },

    watchFeedback(onData, onError) {
      return onSnapshot(
        query(collection(db, "feedback"), orderBy("createdAt", "desc"), limit(1000)),
        (snap) => onData(snap.docs.map((d) => plain(d))),
        (e) => onError(toAdminError(e)),
      )
    },
    watchImportIssues(onData, onError) {
      return onSnapshot(
        query(collection(db, "importIssues"), orderBy("createdAt", "desc"), limit(1000)),
        (snap) => onData(snap.docs.map((d) => plain(d))),
        (e) => onError(toAdminError(e)),
      )
    },
    watchImportFiles(onData, onError) {
      return onSnapshot(
        query(collection(db, "importFiles"), orderBy("createdAt", "desc"), limit(200)),
        (snap) => onData(snap.docs.map((d) => plain(d))),
        (e) => onError(toAdminError(e)),
      )
    },
    watchApps(onData, onError) {
      // Sorted in the UI, so one without an order still shows.
      return onSnapshot(
        collection(db, "apps"),
        (snap) => onData(snap.docs.map((d) => plain(d))),
        (e) => onError(toAdminError(e)),
      )
    },
    watchBlocked(onData, onError) {
      return onSnapshot(
        collection(db, "blocked"),
        (snap) => onData(snap.docs.map((d) => plain(d))),
        (e) => onError(toAdminError(e)),
      )
    },
    watchHiddenLogos(onData, onError) {
      return onSnapshot(
        doc(db, "config", "logos"),
        (snap) => {
          const hidden = snap.data()?.hidden
          onData(Array.isArray(hidden) ? hidden.filter((k): k is string => typeof k === "string") : [])
        },
        (e) => onError(toAdminError(e)),
      )
    },
    watchThread(feedbackId, onData, onError) {
      // Opening doesn't mark it seen: Mark seen, or a reply, does.
      return onSnapshot(
        query(collection(db, "feedback", feedbackId, "messages"), orderBy("createdAt")),
        (snap) => onData(snap.docs.map((d) => plain(d))),
        (e) => onError(toAdminError(e)),
      )
    },

    async sendReply(fb, text) {
      const batch = writeBatch(db)
      batch.set(doc(collection(db, "feedback", fb.id, "messages")), {
        from: "team",
        text,
        createdAt: serverTimestamp(),
      })
      batch.update(doc(db, "feedback", fb.id), {
        status: "replied",
        lastTeamAt: serverTimestamp(),
        teamCount: increment(1),
        ...(fb.seenAt ? {} : { seenAt: serverTimestamp() }),
      })
      await batch.commit()
    },
    async deleteMessage(feedbackId, messageId) {
      await deleteDoc(doc(db, "feedback", feedbackId, "messages", messageId))
    },
    async markSeen(id) {
      await updateDoc(doc(db, "feedback", id), { status: "seen", seenAt: serverTimestamp() })
    },
    async markUnseen(id) {
      await updateDoc(doc(db, "feedback", id), { status: deleteField(), seenAt: deleteField() })
    },
    async resolve(id, resolution) {
      await updateDoc(doc(db, "feedback", id), { done: true, resolution })
    },
    async reopen(id) {
      await updateDoc(doc(db, "feedback", id), { done: false, resolution: deleteField() })
    },
    async deleteFeedback(id) {
      // A conversation goes with its messages.
      const msgs = await getDocs(collection(db, "feedback", id, "messages"))
      const batch = writeBatch(db)
      for (const d of msgs.docs) batch.delete(d.ref)
      batch.delete(doc(db, "feedback", id))
      await batch.commit()
    },
    async block(sender, text) {
      await setDoc(doc(db, "blocked", sender), {
        createdAt: serverTimestamp(),
        note: String(text || "").slice(0, 60),
      })
    },
    async unblock(sender) {
      await deleteDoc(doc(db, "blocked", sender))
    },

    async setImportIssueDone(id, done) {
      await updateDoc(doc(db, "importIssues", id), { done })
    },
    async deleteImportIssue(id) {
      await deleteDoc(doc(db, "importIssues", id))
    },
    async downloadFile(file, onProgress) {
      // Chunk ids are String(i) (the rules insist), so each can be read
      // on its own and counted; without a count, read them all at once.
      const n = Number(file.chunks) || 0
      let parts: Uint8Array[] = []
      if (n > 0) {
        onProgress(0, n)
        for (let i = 0; i < n; i++) {
          const snap = await getDoc(doc(db, "importFiles", file.id, "chunks", String(i)))
          const data = snap.data()?.data as { toUint8Array?: () => Uint8Array } | undefined
          if (!data?.toUint8Array) {
            parts = []
            break
          }
          parts.push(data.toUint8Array())
          onProgress(i + 1, n)
        }
      }
      if (!parts.length) {
        const snap = await getDocs(query(collection(db, "importFiles", file.id, "chunks"), orderBy("i")))
        parts = snap.docs.map((d) => (d.data().data as { toUint8Array: () => Uint8Array }).toUint8Array())
      }
      if (!parts.length) throw new Error("The file has no parts left; it may have been half deleted.")
      return new Blob(parts as BlobPart[])
    },
    async deleteFile(file, onProgress) {
      onProgress(0, 2)
      const snap = await getDocs(collection(db, "importFiles", file.id, "chunks"))
      onProgress(1, 2)
      // One batch: either the file and all its parts go, or nothing does.
      // A file whose parts went earlier (a half-done delete) still goes.
      const batch = writeBatch(db)
      for (const d of snap.docs) batch.delete(d.ref)
      batch.delete(doc(db, "importFiles", file.id))
      await batch.commit()
      onProgress(2, 2)
      return { chunks: snap.size }
    },

    async saveApp(id, app) {
      if (id) await setDoc(doc(db, "apps", id), app)
      else await addDoc(collection(db, "apps"), app)
    },
    async setAppVisible(id, visible) {
      await updateDoc(doc(db, "apps", id), { visible })
    },
    async deleteApp(id) {
      await deleteDoc(doc(db, "apps", id))
    },
    async saveHiddenLogos(keys) {
      await setDoc(doc(db, "config", "logos"), { hidden: keys })
    },

    async connectAnalytics(): Promise<GaToken> {
      const user = auth.currentUser
      if (!user) throw new Error("Sign in first.")
      const provider = new GoogleAuthProvider()
      provider.addScope(GA_SCOPE)
      provider.setCustomParameters({ login_hint: user.email || "" })
      // Over the signed-in account, so Firestore's sign-in is untouched.
      const result = await reauthenticateWithPopup(user, provider)
      const token = GoogleAuthProvider.credentialFromResult(result)?.accessToken
      if (!token) throw new Error("Google sent no Analytics access.")
      const raw = (result as unknown as { _tokenResponse?: { oauthExpireIn?: unknown } })._tokenResponse
      const secs = Number(raw?.oauthExpireIn) || 3600
      return { token, email: user.email || "", exp: Date.now() + secs * 1000 }
    },
    analyticsFetch(method, body, token) {
      return fetch(`${GA_URL}:${method}`, {
        method: "POST",
        body: JSON.stringify(body),
        headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
      })
    },
  }
}

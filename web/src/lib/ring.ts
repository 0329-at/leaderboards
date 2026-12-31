import type { Booth } from '../ring/booth'
import type { CreateRing } from '../ring/types'

interface Kit { createRing: CreateRing; createBooth: () => Booth }
/** The script tag this page came from. It is only known while the script first runs. */
const self = typeof document === 'undefined' ? null : (document.currentScript as HTMLScriptElement | null)
let wait: Promise<Kit | null> | null = null
let can: boolean | null = null

export function canDraw(): boolean {
  if (can !== null) return can
  try {
    return (can = !!document.createElement('canvas').getContext('webgl2'))
  } catch {
    return (can = false)
  }
}

/** Fetches everything 3D the first time somebody needs it. Without it, the drawings stay. */
export function loadKit(): Promise<Kit | null> {
  if (!canDraw()) return Promise.resolve(null)
  if (import.meta.env.DEV) return (wait ??= Promise.all([import('../ring/ring'), import('../ring/booth')]).then(([a, b]) => ({ ...a, ...b })))
  return (wait ??= new Promise((done) => {
    const tag = document.createElement('script')
    tag.src = self?.dataset.ring ?? self?.src.replace('app.js', 'ring.js') ?? 'assets/ring.js'
    tag.onload = () => done((window as { CompilerBench3D?: Kit }).CompilerBench3D ?? null)
    tag.onerror = () => done(null)
    document.head.append(tag)
  }))
}

let booth: Promise<Booth | null> | null = null
/** One photo studio for the whole page. */
export function loadBooth(): Promise<Booth | null> {
  return (booth ??= loadKit().then((kit) => {
    try {
      return kit?.createBooth() ?? null
    } catch {
      return null
    }
  }))
}

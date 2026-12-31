import type { Pose } from '../motion/clip'
import type { Ring } from '../ring/types'
import { loadKit } from './ring'
import type { Fighter } from './types'

/** Pictures of the real 3D stage, for cards and backgrounds. A second ring takes them one at a time while nothing else is going on. */
interface Job { stage: number; key: string; w: number; h: number; pair: [Fighter, Fighter] | null; poses: [Pose, Pose][]; done: (shots: HTMLCanvasElement[] | null) => void }

const album = new Map<string, Promise<HTMLCanvasElement[] | null>>()
const queue: Job[] = []
let busy = false
let ring: { it: Ring; canvas: HTMLCanvasElement; stage: number } | null = null
let closing = 0
/** How long the second ring waits for more work before it gives its memory back. */
const LINGER = 5000

const frame = () => new Promise((done) => requestAnimationFrame(done))
const quiet = () => new Promise((done) => (window.requestIdleCallback ? window.requestIdleCallback(done, { timeout: 1500 }) : window.setTimeout(done, 120)))

async function open() {
  const kit = await loadKit()
  if (!kit) return null
  const canvas = document.createElement('canvas')
  try {
    return { it: kit.createRing(canvas, { speed: () => 1, still: true }), canvas, stage: -1 }
  } catch {
    return null
  }
}

async function work() {
  if (busy) return
  busy = true
  window.clearTimeout(closing)
  while (queue.length) {
    // Building a place takes the longest, so do everything there first.
    const next = Math.max(0, queue.findIndex((j) => j.stage === ring?.stage))
    const job = queue.splice(next, 1)[0]!
    await quiet()
    ring ??= await open()
    if (!ring) {
      job.done(null)
      continue
    }
    const { it, canvas } = ring
    if (ring.stage !== job.stage) it.scene(job.stage)
    ring.stage = job.stage
    const { w, h, pair } = job
    const wide = h * 0.47
    const x = pair ? Math.max(wide * 0.86, w * 0.25) : -w * 2
    it.mood(1)
    pair?.forEach((f, n) => it.dress(n as 0 | 1, f, f.color))
    it.size(w, h, [{ x, floor: h * 0.9, width: wide }, { x: w - x, floor: h * 0.9, width: wide }], 0, null)
    const shots: HTMLCanvasElement[] = []
    for (const poses of job.poses) {
      if (pair) poses.forEach((p, n) => it.pose(n as 0 | 1, p, w - x * 2 - wide * 0.72))
      else it.size(w, h, [{ x, floor: h * 0.9, width: wide }, { x: w - x, floor: h * 0.9, width: wide }], 0, null)
      // The ring draws in this frame, before we get our turn in it.
      await frame()
      const shot = document.createElement('canvas')
      shot.width = canvas.width
      shot.height = canvas.height
      shot.getContext('2d')?.drawImage(canvas, 0, 0)
      shots.push(shot)
    }
    job.done(shots)
  }
  busy = false
  closing = window.setTimeout(() => {
    ring?.it.stop()
    ring = null
  }, LINGER)
}

function take(key: string, job: Omit<Job, 'done' | 'key'>) {
  let shots = album.get(key)
  if (!shots) {
    shots = new Promise((done) => queue.push({ ...job, key, done }))
    album.set(key, shots)
    void work()
  }
  return shots
}
/** A place with nobody in it. */
export const place = (stage: number, w: number, h: number) => take(`${stage} ${w} ${h}`, { stage, w, h, pair: null, poses: [[{}, {}]] })
/** Two fighters in a place, once for each pair of poses. */
export const duel = (stage: number, w: number, h: number, pair: [Fighter, Fighter], poses: [Pose, Pose][]) =>
  take([stage, w, h, ...pair.flatMap((f) => [f.id, f.color])].join(' '), { stage, w, h, pair, poses })

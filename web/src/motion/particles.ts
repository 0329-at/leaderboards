/** Everything that flies through the air. The bits know nothing about how they are drawn: here on a flat canvas, or in ring/bits.ts in 3D. */
import { tempo } from './puppet'

/** Page pixels inside the stage. `z` comes towards you, and only the 3D stage can see it. */
export interface Spot { x: number; y: number; z?: number }
export type Shape = 'dot' | 'spark' | 'shard' | 'ring' | 'smoke' | 'glyph' | 'line' | 'paper' | 'path' | 'glow' | 'prop' | 'veil'
export interface Bit {
  shape: Shape; x: number; y: number; z: number; vx: number; vy: number; vz: number; g: number; drag: number; age: number; life: number
  size: number; grow: number; turn: number; spin: number; color: string; text: string; points: Spot[]; lit: boolean
  /** Turns per second around the upright axis, in radians. */
  flip: number
  /** The height it bounces off, and how much speed it keeps. */
  floor: number; bounce: number
}
const TAU = Math.PI * 2
const rand = (a: number, b: number) => a + Math.random() * (b - a)
const MOST = 1200

/** The bits themselves: where they are, and what happens when. */
export function createBits(wake: () => void = () => {}) {
  let bits: Bit[] = []
  let cues: { at: number; act: () => void }[] = []
  let clock = 0
  return {
    list: () => bits,
    busy: () => bits.length + cues.length > 0,
    add(shape: Shape, p: Spot, color: string, more: Partial<Bit> = {}) {
      if (bits.length > MOST) return
      bits.push({ shape, x: p.x, y: p.y, z: p.z ?? 0, vx: 0, vy: 0, vz: 0, g: 0, drag: 1, age: 0, life: 500, size: 4, grow: 0, turn: 0, spin: 0, flip: 0, floor: Infinity, bounce: 0, color, text: '', points: [], lit: true, ...more })
      wake()
    },
    after(ms: number, act: () => void) {
      cues.push({ at: clock + Math.max(0, ms), act })
      wake()
    },
    clear() { bits = []; cues = [] },
    step(dt: number) {
      clock += dt
      const due = cues.filter((q) => q.at <= clock)
      cues = cues.filter((q) => q.at > clock)
      for (const q of due) q.act()
      const s = dt / 1000
      for (const b of bits) {
        b.age += dt
        const slow = b.drag ** (s * 60)
        b.vx *= slow
        b.vz *= slow
        b.vy = b.vy * slow + b.g * s
        b.x += b.vx * s
        b.y += b.vy * s
        b.z += b.vz * s
        if (b.y > b.floor && b.vy > 0) {
          b.y = b.floor
          b.vy *= -b.bounce
          b.vx *= 0.7
          b.spin *= 0.5
        }
        if (b.shape !== 'ring') b.turn += b.spin * s
      }
      bits = bits.filter((b) => b.age < b.life)
    },
  }
}
export type Bits = ReturnType<typeof createBits>

/** Solid things pop in and shrink away. The ones that last a single step just are. */
export const solidity = (b: Bit) => (b.life < 200 ? 1 : Math.min(1, b.age / 90, (1 - b.age / b.life) * 6))

/** Handfuls of bits that belong together. */
export function painter({ add, after, clear }: Pick<Bits, 'add' | 'after' | 'clear'>) {
  const spray = (n: number, make: (i: number) => void) => { for (let i = 0; i < n; i++) make(i) }
  return {
    add, after, clear,
    burst(p: Spot, color: string, n: number, speed: number, lean = 0) {
      spray(n, () => {
        const a = rand(0, TAU)
        const v = rand(0.25, 1) * speed
        add('spark', p, Math.random() < 0.3 ? '#fff3cf' : color, { vx: Math.cos(a) * v + lean * speed * 0.5, vy: Math.sin(a) * v, g: 700, drag: 0.94, life: rand(280, 700), size: rand(2, 5) })
      })
    },
    shards(p: Spot, color: string, n: number, speed: number) {
      spray(n, () => add('shard', p, color, { vx: rand(-1, 1) * speed, vy: rand(-1.2, 0.2) * speed, g: 1500, drag: 0.98, life: rand(500, 1100), size: rand(4, 11), spin: rand(-14, 14), lit: false }))
    },
    ring: (p: Spot, color: string, size: number, life = 420, flat = 1) => add('ring', p, color, { size: 8, grow: size, life, turn: flat }),
    dust(p: Spot, n: number, wide = 1) {
      spray(n, () => add('smoke', p, '#cfc4e6', { vx: rand(-170, 170) * wide, vy: rand(-60, -5), drag: 0.93, life: rand(400, 900), size: rand(12, 24), grow: 34, lit: false }))
    },
    gather(p: Spot, color: string, ms: number, n = 34) {
      spray(n, (i) => after((i / n) * ms * 0.7, () => {
        const a = rand(0, TAU)
        const d = rand(80, 170)
        add('dot', { x: p.x + Math.cos(a) * d, y: p.y + Math.sin(a) * d }, color, { vx: -Math.cos(a) * d * 2.8, vy: -Math.sin(a) * d * 2.8, life: 340, size: rand(2, 5) })
      }))
      add('glow', p, color, { size: 40, grow: 90, life: ms })
    },
    ray(a: Spot, b: Spot, color: string, size: number, life = 420) { add('line', a, color, { points: [a, b], size, life }) },
    lightning(a: Spot, b: Spot, color: string) {
      const points = Array.from({ length: 11 }, (_, i) => ({ x: a.x + (b.x - a.x) * i / 10 + (i % 10 ? rand(-26, 26) : 0), y: a.y + (b.y - a.y) * i / 10 }))
      add('path', a, color, { points, size: 6, life: 520 })
      const fork = points.slice(3, 7).map((q, i) => ({ x: q.x + i * rand(16, 34) * (Math.random() < 0.5 ? -1 : 1), y: q.y }))
      add('path', a, color, { points: fork, size: 3, life: 400 })
    },
    confetti(wide: number, colors: string[]) {
      spray(130, (i) => after(i * 14, () => add('paper', { x: rand(0, wide), y: -12 }, colors[i % colors.length]!, { vx: rand(-50, 50), vy: rand(80, 220), g: 60, drag: 0.995, life: rand(2200, 3800), size: rand(6, 12), spin: rand(-5, 5), turn: rand(0, 6), lit: false })))
    },
  }
}
export type Show = ReturnType<typeof painter>

/** The flat version, for machines without 3D. It only runs while something is on screen. */
export function createShow(canvas: HTMLCanvasElement) {
  const ctx = canvas.getContext?.('2d') ?? null
  const bits = createBits(wake)
  let last = 0
  let frame = 0
  let scale = 1

  function resize() {
    scale = Math.min(2, window.devicePixelRatio || 1)
    canvas.width = Math.round(canvas.offsetWidth * scale)
    canvas.height = Math.round(canvas.offsetHeight * scale)
  }
  function wake() {
    if (!ctx || frame) return
    if (canvas.width !== Math.round(canvas.offsetWidth * scale)) resize()
    last = 0
    frame = requestAnimationFrame(tick)
  }
  function clear() {
    bits.clear()
    cancelAnimationFrame(frame)
    frame = 0
    ctx?.clearRect(0, 0, canvas.width, canvas.height)
  }

  function draw(b: Bit) {
    const c = ctx!
    const t = b.age / b.life
    const left = 1 - t
    c.globalCompositeOperation = b.lit ? 'lighter' : 'source-over'
    c.fillStyle = c.strokeStyle = b.color
    const size = Math.max(0, b.size + b.grow * t)
    if (b.shape === 'ring') {
      c.globalAlpha = left * 0.75
      c.lineWidth = Math.max(0.5, 9 * left)
      c.beginPath()
      c.ellipse(b.x, b.y, size, size * (b.turn || 1), 0, 0, TAU)
      c.stroke()
    } else if (b.shape === 'spark') {
      c.globalAlpha = left
      c.lineWidth = b.size * left
      c.lineCap = 'round'
      c.beginPath()
      c.moveTo(b.x, b.y)
      c.lineTo(b.x - b.vx * 0.045, b.y - b.vy * 0.045)
      c.stroke()
    } else if (b.shape === 'line' || b.shape === 'path') {
      c.globalAlpha = left
      c.lineCap = c.lineJoin = 'round'
      for (const [wide, tint] of [[size * 2.6, b.color], [size, '#fff']] as const) {
        c.strokeStyle = tint
        c.lineWidth = wide * left
        c.globalAlpha = left * (tint === '#fff' ? 0.95 : 0.4)
        c.beginPath()
        b.points.forEach((p, i) => (i ? c.lineTo(p.x, p.y) : c.moveTo(p.x, p.y)))
        c.stroke()
      }
    } else if (b.shape === 'glow' || b.shape === 'smoke') {
      const fog = c.createRadialGradient(b.x, b.y, 0, b.x, b.y, Math.max(1, size))
      fog.addColorStop(0, b.color)
      fog.addColorStop(1, 'transparent')
      // Glows ease in as well as out, so nothing ever flashes.
      c.globalAlpha = Math.sin(Math.PI * Math.min(1, t + 0.12)) * (b.shape === 'glow' ? 0.5 : 0.28)
      c.fillStyle = fog
      c.beginPath()
      c.arc(b.x, b.y, size, 0, TAU)
      c.fill()
    } else if (b.shape === 'veil') {
      c.globalAlpha = Math.min(1, t * 6, left * 4) * size
      c.globalCompositeOperation = 'source-over'
      c.fillRect(0, 0, canvas.offsetWidth, canvas.offsetHeight)
    } else {
      c.globalAlpha = Math.min(1, left * 2)
      c.save()
      c.translate(b.x, b.y)
      c.rotate(b.turn)
      if (b.shape === 'prop') {
        const s = size * solidity(b) / 24
        c.scale(s * Math.max(0.15, Math.abs(Math.cos(b.flip * b.age / 1000))), s)
        c.translate(-12, -12)
        c.fill(new Path2D(b.text), 'evenodd')
      } else if (b.shape === 'glyph') {
        c.font = `900 ${size}px "Saira Variable", Saira, sans-serif`
        c.textAlign = 'center'
        c.fillText(b.text, 0, size / 3)
      } else if (b.shape === 'paper') c.fillRect(-size / 2, -size * Math.abs(Math.cos(b.age / 90)) / 2, size, size * Math.abs(Math.cos(b.age / 90)))
      else if (b.shape === 'shard') {
        c.beginPath()
        c.moveTo(size, 0); c.lineTo(-size * 0.6, size * 0.5); c.lineTo(-size * 0.3, -size * 0.6)
        c.fill()
      } else {
        c.beginPath()
        c.arc(0, 0, size * (0.4 + left * 0.6), 0, TAU)
        c.fill()
      }
      c.restore()
    }
  }

  function tick(t: number) {
    const dt = Math.min(50, t - (last || t)) * tempo.speed
    last = t
    bits.step(dt)
    ctx!.setTransform(scale, 0, 0, scale, 0, 0)
    ctx!.clearRect(0, 0, canvas.width, canvas.height)
    for (const b of bits.list()) draw(b)
    frame = bits.busy() ? requestAnimationFrame(tick) : 0
  }
  return { ...painter({ ...bits, clear }), resize }
}

import { Mesh, MeshBasicMaterial, PlaneGeometry, Shape, ShapeGeometry, Vector2 } from 'three'
import type { BufferGeometry, Color, Group } from 'three'
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js'
import type { Balloon } from '../lib/types'
import { paint } from './paint'

type Line = Vector2[]
const INK = '#14101f'
const PAPER = '#fbfaf5'
/** The outline, as thin as a pen draws it. */
const PEN = 0.017
/** The solid shadow under the balloon, and the printed dots under that. */
const [DROP, DOTS] = [0.06, 0.16]
/** Pixels of lettering per unit of stage. */
const FINE = 230
const v = (x: number, y: number) => new Vector2(x, y)

/** `size` is the height of a row. `wide` is about how many letters go in one. */
const LETTERS: Record<string, { font: string; size: number; wide: number; loud?: boolean }> = {
  plain: { font: '700 # "Saira Variable", Saira, sans-serif', size: 0.235, wide: 18 },
  loud: { font: 'italic 900 # "Saira Variable", Saira, sans-serif', size: 0.262, wide: 14, loud: true },
  quiet: { font: 'italic 500 # "Saira Variable", Saira, sans-serif', size: 0.22, wide: 18 },
  code: { font: '600 # "Chakra Petch", monospace', size: 0.215, wide: 19 },
}

/** Breaks a line into rows of about the same length, wide rather than tall. */
export function rows(text: string, wide = 17): string[] {
  // Some languages do not put spaces between words. Those may break anywhere.
  const gap = /\s/.test(text.trim()) ? ' ' : ''
  const words = text.trim().split(gap ? /\s+/ : '')
  const n = Math.max(1, Math.ceil(text.length / wide))
  const goal = text.length / n
  const out = ['']
  for (const w of words) {
    const now = out.at(-1)!
    if (now && now.length + w.length / 2 > goal && out.length < n + 1) out.push(w)
    else out[out.length - 1] = now ? `${now}${gap}${w}` : w
  }
  return out
}

/** A stretched circle. A higher `square` has fuller corners. */
const egg = (a: number, b: number, square: number, t: number, far = 1) => {
  const [c, s] = [Math.cos(t), Math.sin(t)]
  const r = (Math.abs(c) ** square + Math.abs(s) ** square) ** (-1 / square) * far
  return v(c * r * a, s * r * b)
}
const around = (n: number, make: (t: number, i: number) => Vector2): Line => Array.from({ length: n }, (_, i) => make((i / n) * Math.PI * 2 - Math.PI / 2, i))
function bow(from: Vector2, mid: Vector2, to: Vector2, n: number): Line {
  return Array.from({ length: n }, (_, i) => {
    const t = i / n
    return v((1 - t) ** 2 * from.x + 2 * t * (1 - t) * mid.x + t * t * to.x, (1 - t) ** 2 * from.y + 2 * t * (1 - t) * mid.y + t * t * to.y)
  })
}
/** Tips on the outside, joined by curves that sag inwards. Bumps are the same thing the other way round. */
function starry(a: number, b: number, n: number, tip: (i: number) => number, sag: number): Line {
  const tips = around(n, (t, i) => egg(a, b, 2.4, t + 0.12, tip(i)))
  return tips.flatMap((p, i) => {
    const q = tips[(i + 1) % n]!
    const mid = egg(a, b, 2.4, ((i + 0.5) / n) * Math.PI * 2 - Math.PI / 2 + 0.12, sag)
    return bow(p, mid, q, 9)
  })
}
const uneven = (i: number) => Math.sin(i * 2.7) * 0.5 + Math.sin(i * 1.3 + 1) * 0.5

/** Outlines around a text of 2a by 2b. Every one goes round once, against the clock. */
export const SHAPES: Record<string, (a: number, b: number) => Line> = {
  oval: (a, b) => around(90, (t) => egg(a * 1.24, b * 1.36, 2.3, t)),
  round: (a, b) => around(90, (t) => egg(Math.max(a * 1.2, b * 1.25), Math.max(b * 1.42, a * 0.62), 2.15, t)),
  box: (a, b) => around(120, (t) => egg(a * 1.07 + 0.06, b * 1.12 + 0.06, 14, t)),
  cloud: (a, b) => starry(a * 1.16, b * 1.3, Math.round(8 + a * 3), () => 1, 1.36),
  puff: (a, b) => starry(a * 1.14, b * 1.28, 7, (i) => 1 + uneven(i) * 0.05, 1.62),
  burst: (a, b) => starry(a * 1.2, b * 1.4, 13, (i) => 1.24 + uneven(i) * 0.09, 0.86),
  jag: (a, b) => around(2 * Math.round(9 + a * 3), (t, i) => egg(a * 1.16, b * 1.32, 2.6, t, i % 2 ? 1 : 1.27 + uneven(i) * 0.1)),
  flash: (a, b) => starry(a * 1.22, b * 1.42, 15, (i) => 1.34 + uneven(i * 1.7) * 0.26, 0.8),
  wobble: (a, b) => around(150, (t) => egg(a * 1.24, b * 1.38, 2.4, t, 1 + 0.035 * Math.sin(t * 17) + 0.02 * Math.sin(t * 31))),
  dashed: (a, b) => around(120, (t) => egg(a * 1.22, b * 1.36, 2.3, t)),
}

/** From the balloon at the top to whoever is talking, at (x, y). */
export const TAILS: Record<string, (root: number, top: number, x: number, y: number) => Line[]> = {
  none: () => [],
  point: (r, top, x, y) => [[v(r - 0.11, top), v(x, y), v(r + 0.13, top)]],
  curl: (r, top, x, y) => [[...bow(v(r - 0.15, top), v(r + (x - r) * 0.1 - 0.02, y + 0.12), v(x, y), 10), ...bow(v(x, y), v(r + (x - r) * 0.6 + 0.12, y + 0.18), v(r + 0.17, top), 10), v(r + 0.17, top)]],
  spike: (r, top, x, y) => [[v(r - 0.17, top), v(x + (x - r) * 0.5, y - 0.12), v(r + 0.16, top)]],
  // The zigzag that means it came out of a speaker.
  bolt: (r, top, x, y) => {
    const s = Math.sign(x - r) || 1
    const m = (top + y) / 2
    const line = [v(r - s * 0.09, top), v(r - s * 0.02, m - 0.02), v(r - s * 0.12, m - 0.03), v(x, y - 0.04), v(r + s * 0.09, m + 0.03), v(r + s * 0.01, m + 0.05), v(r + s * 0.12, top)]
    return [s > 0 ? line : line.reverse()]
  },
  dots: (r, _, x, y) => [[0.092, 0.2, 0.62], [0.052, 0.75, 1]].map(([size, across, down]) => around(28, (t) => v(r + (x - r) * across! * 1.4 + Math.cos(t) * size! * 1.25, (y + 0.4) - 0.4 * down! + Math.sin(t) * size!))),
}

/** Moves a line outwards by the width of the pen. */
function grow(line: Line, by: number): Line {
  let area = 0
  line.forEach((p, i) => { area += p.cross(line[(i + 1) % line.length]!) })
  const way = area > 0 ? 1 : -1
  return line.map((p, i) => {
    const a = p.clone().sub(line[(i - 1 + line.length) % line.length]!).normalize()
    const b = line[(i + 1) % line.length]!.clone().sub(p).normalize()
    const n = v(a.y + b.y, -a.x - b.x)
    if (n.lengthSq() < 1e-6) n.set(a.x, a.y)
    n.normalize()
    // Sharp corners need more, up to a point.
    return n.multiplyScalar((by * way) / Math.max(0.3, Math.abs(n.x * a.y - n.y * a.x))).add(p)
  })
}
const flat = (line: Line) => new ShapeGeometry(new Shape(line))
/** A pen stroke through some points, thin at the ends when `sharp`. */
function stroke(line: Line, wide: number, sharp = false): BufferGeometry {
  const side = line.map((p, i) => {
    const d = (line[i + 1] ?? p).clone().sub(line[i - 1] ?? p).normalize()
    return v(-d.y, d.x).multiplyScalar(wide * (sharp ? Math.sin(Math.PI * Math.min(0.85, 0.3 + i / line.length)) : 1))
  })
  return flat([...line.map((p, i) => p.clone().add(side[i]!)), ...line.map((p, i) => p.clone().sub(side[i]!)).reverse()])
}

interface Marks { strokes: BufferGeometry[]; bits: Line[]; letters: { text: string; x: number; y: number; size: number; turn: number }[] }
/** The little things around a balloon. `a` and `b` are half its size, and `s` is the side away from the tail. */
export const MARKS: Record<string, (a: number, b: number, s: number) => Partial<Marks>> = {
  dashes: (a, b) => ({ strokes: [[1, 0.62, 0.95], [1, 0.7, 0.86], [-1, 0.62, 0.95], [-1, 0.7, 0.86]].map(([side, from, to], i) => stroke(Array.from({ length: 8 }, (_, k) => {
    const p = egg(a, b, 2.3, from! + ((to! - from!) * k) / 7, 1.1 + (i % 2) * 0.075)
    return v(p.x * side!, p.y)
  }), 0.011, true)) }),
  ticks: (a, b, s) => ({ strokes: [0.55, 0.78, 1.02].map((t, i) => stroke([1.12, 1.18, 1.3 + (i === 1 ? 0.07 : 0)].map((far) => { const p = egg(a, b, 2.2, t, far); return v(p.x * s, p.y) }), 0.013, true)) }),
  rays: (a, b) => ({ strokes: Array.from({ length: 9 }, (_, i) => {
    const t = -0.35 + (i / 8) * (Math.PI + 0.7)
    return stroke([1.04, 1.12, 1.2 + (i % 2) * 0.07].map((far) => egg(a, b, 2.2, t, far)), 0.012, true)
  }) }),
  star: (a, b, s) => ({
    bits: [around(10, (t, i) => v(s * a * 0.93, b * 0.98).add(v(Math.cos(t + 0.35), Math.sin(t + 0.35)).multiplyScalar(i % 2 ? 0.17 : 0.075)))],
    strokes: [stroke(bow(v(s * a * 0.62, b * 1.08), v(s * a * 0.7, b * 1.22), v(s * a * 0.8, b * 1.17), 7), 0.012, true)],
  }),
  bang: (a, b, s) => ({ letters: [{ text: '!', x: s * a * 0.94, y: b * 0.86, size: 0.56, turn: -s * 0.3 }] }),
  what: (a, b, s) => ({ letters: [{ text: '?', x: s * a * 0.96, y: b * 0.8, size: 0.5, turn: -s * 0.22 }] }),
  sweat: (a, b, s) => ({ bits: [[0.92, 0.95, 0.075, 0.5], [1.1, 0.62, 0.06, 0.85], [0.7, 1.16, 0.055, 0.25]].map(([x, y, r, turn]) => {
    const lean = -s * turn!
    return around(24, (t) => { const d = 1 + Math.max(0, Math.sin(t)) ** 5 * 1.1; return v(Math.cos(t) * r! * (Math.sin(t) > 0 ? 1 - Math.sin(t) * 0.4 : 1), Math.sin(t) * r! * d).rotateAround(v(0, 0), lean).add(v(s * a * x!, b * y!)) })
  }) }),
  puffs: (a, b, s) => ({ bits: [[0.86, 1.06, 0.11], [1.1, 0.78, 0.065]].map(([x, y, r]) => starry(r! * 1.15, r! * 0.85, 5, () => 1, 1.5).map((p) => p.add(v(s * a * x!, b * y!)))) }),
}

/** Printed dots, in the speaker's own colour. */
function halftone(color: Color) {
  const map = paint(64, 64, (c) => {
    c.fillStyle = `#${color.getHexString()}`
    for (const [x, y] of [[16, 16], [48, 48]] as const) { c.beginPath(); c.arc(x, y, 11.5, 0, 7); c.fill() }
  }, [14, 14])
  return new MeshBasicMaterial({ map, transparent: true, opacity: 0.9, depthWrite: false })
}

/** Draws one balloon around a line. Its middle is at 0 and the tail points to `lean`. */
export function createBalloon(root: Group, line: string, style: Balloon, color: Color, lean: number) {
  const type = LETTERS[style.letters]!
  const text = rows(type.loud ? line.toUpperCase() : line, type.wide)
  const font = (px: number) => type.font.replace('#', `${px}px`)
  let wide = 0
  paint(8, 8, (c) => { c.font = font(100); wide = Math.max(...text.map((l) => c.measureText(l).width)) * type.size * 0.0082 }).dispose()
  const [a, b] = [Math.max(0.36, wide / 2 + 0.07), (text.length * type.size) / 2 + 0.05]
  const body = SHAPES[style.shape]!(a, b)
  const half = { w: Math.max(...body.map((p) => Math.abs(p.x))), h: Math.max(...body.map((p) => Math.abs(p.y))) }
  // The tail starts inside the balloon and ends a bit below it.
  const foot = lean * half.w * 0.22
  const low = Math.max(...body.filter((p) => p.y < 0 && Math.abs(p.x - foot) < 0.12).map((p) => -p.y), b)
  const extra: Marks = { strokes: [], bits: [], letters: [] }
  for (const m of style.marks) {
    const { strokes = [], bits = [], letters = [] } = MARKS[m]!(half.w, half.h, -lean)
    extra.strokes.push(...strokes)
    extra.bits.push(...bits)
    extra.letters.push(...letters)
  }
  const solid = [body, ...TAILS[style.tail]!(foot, -low + 0.12, foot + lean * 0.2, -low - 0.36), ...extra.bits]
  const inked = solid.map((l) => grow(l, PEN))

  let order = 10
  const add = (list: BufferGeometry[], m: MeshBasicMaterial, z: number, x = 0, y = 0) => {
    if (!list.length) return
    const g = mergeGeometries(list)
    list.forEach((each) => each.dispose())
    const mesh = new Mesh(g, m)
    mesh.position.set(x, y, z)
    mesh.renderOrder = order++
    root.add(mesh)
  }
  const ink = () => new MeshBasicMaterial({ color: INK })
  // Printed paper takes no light from the ring, or the lamps would burn the words away.
  const quiet = style.shape === 'dashed'
  add(solid.map(flat), halftone(color), -0.05, DOTS, -DOTS)
  if (!quiet) {
    add([0.25, 0.5, 0.75, 1].flatMap((k) => inked.map((l) => flat(l).translate(DROP * k, -DROP * k, 0))), ink(), -0.03)
    add(inked.map(flat), ink(), -0.012)
  }
  add(solid.map(flat), new MeshBasicMaterial({ color: PAPER }), 0)
  if (quiet) {
    // A broken outline: this one is not meant for everybody.
    const step = 6
    for (let i = 0; i + step <= body.length; i += step) extra.strokes.push(stroke(body.slice(i, i + step - 2), PEN * 0.75))
  }
  add(extra.strokes, ink(), 0.012)

  const print = (w: number, h: number, draw: (c: CanvasRenderingContext2D) => void, x: number, y: number, turn = 0) => {
    const map = paint(Math.ceil(w * FINE), Math.ceil(h * FINE), (c) => {
      c.textAlign = 'center'
      c.textBaseline = 'middle'
      c.lineJoin = 'round'
      draw(c)
    })
    const mesh = new Mesh(new PlaneGeometry(w, h), new MeshBasicMaterial({ map, transparent: true, depthWrite: false }))
    mesh.position.set(x, y, 0.02)
    mesh.rotation.z = turn
    mesh.renderOrder = order++
    root.add(mesh)
  }
  print(a * 2.2, b * 2.2, (c) => {
    const { width, height } = c.canvas
    c.fillStyle = INK
    c.font = font(type.size * FINE * 0.82)
    text.forEach((l, i) => c.fillText(l, width / 2, height / 2 + (i - (text.length - 1) / 2) * type.size * FINE))
  }, 0, 0)
  for (const l of extra.letters) print(l.size, l.size, (c) => {
    const s = c.canvas.width
    c.font = `italic 900 ${s * 0.82}px "Saira Variable", Saira, sans-serif`
    c.strokeStyle = c.fillStyle = INK
    c.lineWidth = s * 0.07
    for (let k = 0; k <= 5; k++) { c.fillText(l.text, s / 2 + k * s * 0.014, s / 2 + k * s * 0.014); c.strokeText(l.text, s / 2 + k * s * 0.014, s / 2 + k * s * 0.014) }
    c.fillStyle = PAPER
    c.fillText(l.text, s / 2, s / 2)
  }, l.x, l.y, l.turn)
  return { w: half.w * 2, h: half.h * 2 }
}

import type { Part } from './types'

export interface Sketch { d: string; back: boolean; paint: string; color?: string | undefined; move?: string | undefined }
type Spot = [number, number]
const spot = (x: number, y: number) => `${+x.toFixed(1)} ${+y.toFixed(1)}`
const loop = (points: Spot[]) => `M${points.map(([x, y]) => spot(x, y)).join('L')}z`
const box = (x: number, y: number, w: number, h: number, r: number) =>
  `M${spot(x - w / 2 + r, y - h / 2)}h${+(w - r * 2).toFixed(1)}q${r} 0 ${r} ${r}v${+(h - r * 2).toFixed(1)}q0 ${r} ${-r} ${r}h${+(r * 2 - w).toFixed(1)}q${-r} 0 ${-r} ${-r}v${+(r * 2 - h).toFixed(1)}q0 ${-r} ${r} ${-r}z`

/** Things on the back of a flat drawing would be hidden, so they peek out behind it. */
const PEEK = 56

const DRAW: Record<string, (p: Part, x: number, y: number) => string> = {
  horn({ points = [], thick = 10 }) {
    const sides = points.map(([x, y], i): [Spot, Spot] => {
      const [a, b] = [points[Math.max(0, i - 1)]!, points[Math.min(points.length - 1, i + 1)]!]
      const [dx, dy] = [b[0]! - a[0]!, b[1]! - a[1]!]
      const r = (thick * (1 - i / (points.length - 1))) / Math.hypot(dx, dy)
      return [[x! - dy * r, y! + dx * r], [x! + dy * r, y! - dx * r]]
    })
    return loop([...sides.map(([a]) => a), ...sides.map(([, b]) => b).toReversed()])
  },
  cone({ wide = 20, tall = 40, lean = 0 }, x, y) {
    const [c, s] = [Math.cos(lean * Math.PI / 180), Math.sin(lean * Math.PI / 180)]
    return loop(([[0, -tall / 2], [wide / 2, tall / 2], [-wide / 2, tall / 2]] as Spot[]).map(([a, b]) => [x + a * c - b * s, y + a * s + b * c]))
  },
  ball: ({ wide = 50, tall = 50 }, x, y) => `M${spot(x - wide / 2, y)}a${wide / 2} ${tall / 2} 0 1 1 ${wide} 0a${wide / 2} ${tall / 2} 0 1 1 ${-wide} 0z`,
  band: ({ tall = 15, out = 3.5 }, x, y) => box(x, y, 120 + out * 2, tall, Math.min(8, tall / 2.2)),
  bar: ({ wide = 40, tall = 5 }, x, y) => box(x, y, wide, tall, tall / 2),
  tank: ({ wide = 30, tall = 80 }, x, y) => box(x, y, wide, tall, wide / 2),
  panel: ({ path = '' }) => path,
  cloth({ pins = [], long = 60, flare = 1.4, wind = [] }) {
    const [a, b] = [pins[0]!, pins[1]!]
    const [dx, dy] = [wind[0] ?? 0, 7 - (wind[1] ?? 0)]
    const far = long / Math.hypot(dx, dy)
    const [mx, my] = [(a[0]! + b[0]!) / 2 + dx * far, (a[1]! + b[1]!) / 2 + dy * far]
    const [wx, wy] = [((b[0]! - a[0]!) / 2) * flare, ((b[1]! - a[1]!) / 2) * flare]
    return `M${spot(a[0]!, a[1]!)}Q${spot((a[0]! + mx - wx) / 2, (a[1]! + my - wy) / 2 - 8)} ${spot(mx - wx, my - wy)}Q${spot(mx + 9, my + 5)} ${spot(mx + wx, my + wy)}Q${spot((b[0]! + mx + wx) / 2, (b[1]! + my + wy) / 2 - 5)} ${spot(b[0]!, b[1]!)}z`
  },
}

/** The flat drawing of what a skin wears, from the same parts the 3D stage uses. The second of a pair is mirrored by whoever draws it. */
export function sketch(parts: Part[] = []): (Sketch & { flip: boolean })[] {
  return parts.flatMap((p) => {
    const back = p.side === 'back' || p.part === 'cloth'
    const reach = (p.wide ?? 0) / 2
    const hidden = back && !!p.at && p.at[0]! - reach >= 40 && p.at[0]! + reach <= 160 && p.part !== 'panel'
    const [x, y] = [(p.at?.[0] ?? 100) - (hidden ? PEEK : 0), p.at?.[1] ?? 80]
    const d = DRAW[p.part]?.(p, x, y)
    if (!d) return []
    return (p.pair ? [false, true] : [false]).map((flip) => ({ d, back, flip, paint: p.paint ?? 'own', color: p.color, move: p.part === 'cloth' ? 'sway' : p.move }))
  })
}

import { ShapePath } from 'three'

/** How many numbers each command takes at a time. */
const TAKES: Record<string, number> = { M: 2, L: 2, H: 1, V: 1, C: 6, S: 4, Q: 4, T: 2, A: 7, Z: 0 }
const NUMBER = /[\s,]*([-+]?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?)/iy
const FLAG = /[\s,]*([01])/y

/** The two flags of an arc may stand right next to other numbers, as in `a2 2 0 012 2`. */
function numbers(kind: string, text: string): number[] {
  const all: number[] = []
  for (let from = 0; ;) {
    const next = kind === 'A' && [3, 4].includes(all.length % 7) ? FLAG : NUMBER
    next.lastIndex = from
    const found = next.exec(text)
    if (!found) return all
    all.push(Number(found[1]))
    from = next.lastIndex
  }
}

/** An arc the way an SVG file writes it, as the piece of an ellipse it is. */
function arc(to: ShapePath, [rx, ry, turn, large, sweep]: number[], [x, y]: [number, number], [u, v]: [number, number]) {
  let [a, b] = [Math.abs(rx!), Math.abs(ry!)]
  if (!a || !b) return void to.lineTo(u, v)
  const t = turn! * Math.PI / 180
  const [c, s] = [Math.cos(t), Math.sin(t)]
  const [dx, dy] = [(x - u) / 2, (y - v) / 2]
  const [p, q] = [c * dx + s * dy, c * dy - s * dx]
  // One that is too small to reach is made just big enough.
  const grow = Math.sqrt(Math.max(1, (p / a) ** 2 + (q / b) ** 2))
  a *= grow
  b *= grow
  const all = (a * q) ** 2 + (b * p) ** 2
  const off = Math.sqrt(Math.max(0, (a * a * b * b - all) / all)) * (large === sweep ? -1 : 1)
  const [mx, my] = [off * a * q / b, -off * b * p / a]
  const from = Math.atan2((q - my) / b, (p - mx) / a)
  let by = Math.atan2((-q - my) / b, (-p - mx) / a) - from
  if (sweep && by < 0) by += Math.PI * 2
  if (!sweep && by > 0) by -= Math.PI * 2
  to.currentPath!.absellipse(c * mx - s * my + (x + u) / 2, s * mx + c * my + (y + v) / 2, a, b, from, from + by, !sweep, t)
}

/** Reads the `d` of an SVG path. three.js has a loader for whole files, which is thirty times as long. */
export function outline(d: string, even = false): ShapePath {
  const path = new ShapePath()
  if (even) path.userData.style = { fillRule: 'evenodd' }
  let [x, y, homeX, homeY] = [0, 0, 0, 0]
  /** The last control point, which S and T mirror. */
  let [px, py] = [0, 0]
  let shut = false
  for (const [, letter, rest] of d.matchAll(/([mlhvcsqtaz])([^mlhvcsqtaz]*)/gi)) {
    const kind = letter!.toUpperCase()
    const near = letter !== kind
    if (kind === 'Z') {
      path.currentPath!.autoClose = shut = true
      ;[x, y] = [homeX, homeY]
      path.currentPath!.currentPoint.set(x, y)
      continue
    }
    if (shut && kind !== 'M') path.moveTo(x, y)
    shut = false
    const all = numbers(kind, rest!)
    const n = TAKES[kind]!
    for (let i = 0; i + n <= all.length; i += n) {
      const v = all.slice(i, i + n)
      if (kind === 'H') v.push(near ? 0 : y)
      if (kind === 'V') v.unshift(near ? 0 : x)
      if (near) for (let k = kind === 'A' ? 5 : 0; k < v.length; k++) v[k]! += (k + (kind === 'A' ? 1 : 0)) % 2 ? y : x
      const [u, w] = v.slice(-2) as [number, number]
      let [hx, hy] = [u, w]
      if (kind === 'M' && !i) {
        path.moveTo(u, w)
        ;[homeX, homeY] = [u, w]
      } else if (kind === 'C') {
        path.bezierCurveTo(v[0]!, v[1]!, v[2]!, v[3]!, u, w)
        ;[hx, hy] = [v[2]!, v[3]!]
      } else if (kind === 'S') {
        path.bezierCurveTo(2 * x - px, 2 * y - py, v[0]!, v[1]!, u, w)
        ;[hx, hy] = [v[0]!, v[1]!]
      } else if (kind === 'Q' || kind === 'T') {
        ;[hx, hy] = kind === 'Q' ? [v[0]!, v[1]!] : [2 * x - px, 2 * y - py]
        path.quadraticCurveTo(hx, hy, u, w)
      } else if (kind === 'A') {
        if (u !== x || w !== y) arc(path, v, [x, y], [u, w])
      } else path.lineTo(u, w)
      ;[x, y, px, py] = [u, w, hx, hy]
    }
  }
  return path
}

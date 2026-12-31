export interface Spot { x: number; y: number }

/** Pushes square marks apart until none overlap. Each stays as near to its own point as it can, inside the box. */
export function spread(points: readonly Spot[], size: number, wide: number, high: number): Spot[] {
  const half = size / 2
  const inside = (v: number, room: number) => Math.min(room - half, Math.max(half, v))
  // Two at the same point would never know which way to go.
  const marks = points.map((p, i) => ({ x: inside(p.x + (i % 3) * 0.01, wide), y: inside(p.y + (i % 2) * 0.01, high) }))
  for (let round = 0; round < 400; round++) {
    let moved = false
    // The pull home fades out, so the last word is always "no overlap".
    const pull = 0.06 * Math.max(0, 1 - round / 200)
    marks.forEach((m, i) => { m.x += (points[i]!.x - m.x) * pull; m.y += (points[i]!.y - m.y) * pull })
    for (let i = 0; i < marks.length; i++) for (let j = i + 1; j < marks.length; j++) {
      const [a, b] = [marks[i]!, marks[j]!]
      const [dx, dy] = [b.x - a.x, b.y - a.y]
      const [ox, oy] = [size - Math.abs(dx), size - Math.abs(dy)]
      if (ox <= 0.01 || oy <= 0.01) continue
      moved = true
      const [px, py] = ox < oy ? [(ox / 2) * (dx < 0 ? -1 : 1), 0] : [0, (oy / 2) * (dy < 0 ? -1 : 1)]
      a.x -= px; a.y -= py; b.x += px; b.y += py
    }
    marks.forEach((m) => { m.x = inside(m.x, wide); m.y = inside(m.y, high) })
    if (!moved && round > 200) break
  }
  return marks
}

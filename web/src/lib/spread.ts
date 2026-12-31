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
    // Every pair, hundreds of times: with fifty marks that is half a million looks, so nothing is made here.
    for (let i = 0; i < marks.length; i++) for (let j = i + 1; j < marks.length; j++) {
      const a = marks[i]!
      const b = marks[j]!
      const dx = b.x - a.x
      const ox = size - Math.abs(dx)
      if (ox <= 0.01) continue
      const dy = b.y - a.y
      const oy = size - Math.abs(dy)
      if (oy <= 0.01) continue
      moved = true
      if (ox < oy) {
        const push = (ox / 2) * (dx < 0 ? -1 : 1)
        a.x -= push
        b.x += push
      } else {
        const push = (oy / 2) * (dy < 0 ? -1 : 1)
        a.y -= push
        b.y += push
      }
    }
    marks.forEach((m) => { m.x = inside(m.x, wide); m.y = inside(m.y, high) })
    if (!moved && round > 200) break
  }
  return marks
}

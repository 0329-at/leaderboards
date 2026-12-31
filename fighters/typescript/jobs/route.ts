import TinyQueue from 'tinyqueue'
import { Dice } from './kit.ts'

export const route = (seed: number, n: number) => {
  const dice = new Dice(seed)
  const roads = Array.from({ length: n }, (_, i) => {
    const out = Array.from({ length: 4 }, () => ({ to: (dice.roll() >>> 0) % n, cost: 1 + (dice.roll() >>> 24) }))
    out.push({ to: (i + 1) % n, cost: 200 })
    return out
  })
  const best = new Array<number>(n).fill(Infinity)
  const queue = new TinyQueue([{ far: 0, at: 0 }], (a, b) => a.far - b.far)
  best[0] = 0
  while (queue.length) {
    const { far, at } = queue.pop()!
    if (far > best[at]) continue
    for (const { to, cost } of roads[at]) {
      if (far + cost < best[to]) {
        best[to] = far + cost
        queue.push({ far: far + cost, at: to })
      }
    }
  }
  return best.reduce((total, far) => (Math.imul(total, 31) + far) | 0, 0)
}

import { Dice, fnv } from './kit.ts'

export const words = (seed: number, n: number) => {
  const dice = new Dice(seed)
  const counts = new Map<string, number>()
  for (let i = 0; i < n; i++) {
    const word = dice.word()
    counts.set(word, (counts.get(word) ?? 0) + 1)
  }
  return [...counts]
    .sort(([a, n], [b, m]) => m - n || (a < b ? -1 : 1))
    .slice(0, 10)
    .reduce((total, [word, count]) => (Math.imul(total, 31) + fnv(word) + count) | 0, 0)
}

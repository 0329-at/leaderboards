import { Dice, fnv } from './kit.ts'

export const words = (seed: number, n: number) => {
  const dice = new Dice(seed)
  const counts = new Map<string, number>()
  for (let i = 0; i < n; i++) {
    const word = dice.word()
    counts.set(word, (counts.get(word) ?? 0) + 1)
  }
  let total = 0
  for (const [word, count] of counts) total = (total + Math.imul(fnv(word), count * count)) | 0
  return total ^ counts.size
}

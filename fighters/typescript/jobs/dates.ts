import { Dice, fnv } from './kit.ts'

const DAY = 86400000

export const dates = (seed: number, n: number) => {
  const dice = new Dice(seed)
  let total = 0
  for (let i = 0; i < n; i++) {
    const days = (dice.roll() >>> 0) % 40000
    const date = new Date(days * DAY)
    const text = date.toISOString().slice(0, 10)
    if (Date.parse(text) !== days * DAY) return 0
    total = (Math.imul(total, 31) + fnv(`${text} ${date.getUTCDay() || 7}`)) | 0
  }
  return total
}

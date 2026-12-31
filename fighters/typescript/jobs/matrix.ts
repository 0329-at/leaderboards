import { Dice } from './kit.ts'

const square = (dice: Dice, n: number) => Array.from({ length: n }, () => Float64Array.from({ length: n }, () => (dice.roll() >>> 8) % 1000))

export const matrix = (seed: number, n: number) => {
  const dice = new Dice(seed)
  const a = square(dice, n)
  const b = square(dice, n)
  const turned = b.map((_, j) => Float64Array.from(b, (row) => row[j]))
  let total = 0
  for (const row of a) {
    for (const column of turned) {
      let cell = 0
      for (let k = 0; k < n; k++) cell += row[k] * column[k]
      total = (Math.imul(total, 31) + cell) | 0
    }
  }
  return total
}

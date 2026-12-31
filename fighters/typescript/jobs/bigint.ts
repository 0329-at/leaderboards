import { Dice, fnv } from './kit.ts'

const product = (dice: Dice, n: number) => {
  let value = 1n
  for (let i = 0; i < n; i++) value *= BigInt((dice.roll() | 1) >>> 0)
  return value
}

export const bigint = (seed: number, n: number, rounds: number) => {
  const dice = new Dice(seed)
  let total = 0
  for (let r = 0; r < rounds; r++) {
    const a = product(dice, n)
    const b = product(dice, n)
    total = (Math.imul(total, 31) + fnv(String(a * (b + 1n)))) | 0
  }
  return total
}

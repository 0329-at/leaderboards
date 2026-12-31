import { Dice } from './kit.ts'

const PATTERN = /[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)/g

const letter = (dice: Dice, n: number) => Array.from({ length: n }, () => {
  const kind = dice.roll() >>> 30
  let piece = dice.word()
  if (kind === 0 || kind === 2) piece += (dice.roll() >>> 20) & 255
  if (kind < 3) piece += `@${dice.word()}.${kind === 2 ? 'xyz' : ['com', 'org', 'net'][(dice.roll() >>> 0) % 3]}`
  return piece
}).join(' ')

export const regex = (seed: number, n: number) => {
  let total = 0
  for (const match of letter(new Dice(seed), n).matchAll(PATTERN)) total = (Math.imul(total, 31) + match.index + match[0].length) | 0
  return total
}

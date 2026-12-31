import { readFileSync, unlinkSync, writeFileSync } from 'node:fs'
import { Dice, fnv } from './kit.ts'

const PATH = 'chore.txt'

export const files = (seed: number, n: number) => {
  const dice = new Dice(seed)
  writeFileSync(PATH, Array.from({ length: n }, () => `${dice.word()}\n`).join(''))
  const lines = readFileSync(PATH, 'utf8').trimEnd().split('\n')
  unlinkSync(PATH)
  return lines.reduce((total, line) => (Math.imul(total, 31) + fnv(line)) | 0, 0)
}

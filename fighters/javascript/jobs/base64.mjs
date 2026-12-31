import { Buffer } from 'node:buffer'
import { Dice, fnv } from './kit.mjs'

export const base64 = (seed, n) => {
  const dice = new Dice(seed)
  const data = Buffer.from(Array.from({ length: n }, () => dice.roll() >>> 24))
  const text = data.toString('base64')
  return Buffer.from(text, 'base64').equals(data) ? fnv(text) : 0
}

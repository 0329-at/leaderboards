import { createHash } from 'node:crypto'
import { Dice } from './kit.mjs'

const sha256 = (data) => createHash('sha256').update(data).digest()

export const digest = (seed, n, rounds) => {
  const dice = new Dice(seed)
  let data = sha256(Uint8Array.from({ length: n }, () => dice.roll() >>> 24))
  for (let r = 0; r < rounds; r++) data = sha256(data)
  return data.readUInt32BE(0)
}

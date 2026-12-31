import { createHash } from 'node:crypto'
import { Dice } from './kit.ts'

const sha256 = (data: Uint8Array) => createHash('sha256').update(data).digest()

export const digest = (seed: number, n: number, rounds: number) => {
  const dice = new Dice(seed)
  let data = sha256(Uint8Array.from({ length: n }, () => dice.roll() >>> 24))
  for (let r = 0; r < rounds; r++) data = sha256(data)
  return data.readUInt32BE(0)
}

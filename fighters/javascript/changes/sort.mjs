import { Dice } from './kit.mjs'

export const sort = (seed, n) => {
  const dice = new Dice(seed)
  const records = Array.from({ length: n }, (_, id) => ({ key: dice.roll() >>> 20, id }))
  records.sort((a, b) => a.key - b.key || b.id - a.id)
  return records.reduce((total, { key, id }) => (Math.imul(total, 31) + (id ^ key)) | 0, 0)
}

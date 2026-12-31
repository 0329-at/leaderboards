import { Dice } from './kit.mjs'

const people = (dice, n) => Array.from({ length: n }, (_, id) => ({
  id,
  name: dice.word(),
  score: dice.roll() >>> 12,
  good: dice.roll() >>> 31 === 1,
  tags: Array.from({ length: dice.roll() >>> 30 }, () => dice.word()),
}))

export const json = (seed, n) => {
  const text = JSON.stringify(people(new Dice(seed), n))
  let total = 0
  for (const { id, name, score, good, tags } of JSON.parse(text)) {
    total = (Math.imul(total, 31) + id + name.length + tags.length + (good ? score : 0)) | 0
  }
  return total
}

import { Dice } from './kit.ts'

interface Person {
  id: number
  name: string
  score: number
  good: boolean
  tags: string[]
}

const people = (dice: Dice, n: number): Person[] => Array.from({ length: n }, (_, id) => ({
  id,
  name: dice.word(),
  score: dice.roll() >>> 12,
  good: dice.roll() >>> 31 === 1,
  tags: Array.from({ length: dice.roll() >>> 30 }, () => dice.word()),
}))

export const json = (seed: number, n: number) => {
  const text = JSON.stringify(people(new Dice(seed), n))
  const parsed: Person[] = JSON.parse(text)
  let total = 0
  for (const { id, name, score, good, tags } of parsed) {
    total = (Math.imul(total, 31) + id + name.length + tags.length + (good ? score : 0)) | 0
  }
  return total
}

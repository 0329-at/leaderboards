import Papa from 'papaparse'
import { Dice } from './kit.mjs'

const CITIES = ['cairo', 'lima', 'oslo', 'tokyo']

const rows = (dice, n) => Array.from({ length: n }, () => {
  const city = CITIES[dice.roll() >>> 30]
  const quoted = dice.roll() >>> 31
  let note = dice.word()
  if (quoted) note += `, "${dice.word()}"`
  return { city, note, amount: dice.roll() >>> 20 }
})

export const csv = (seed, n) => {
  const text = Papa.unparse(rows(new Dice(seed), n))
  const sums = Object.fromEntries(CITIES.map((city) => [city, 0]))
  for (const { city, note, amount } of Papa.parse(text, { header: true }).data) sums[city] += Number(amount) + note.length
  return CITIES.reduce((total, city) => (Math.imul(total, 31) + sums[city]) | 0, 0)
}

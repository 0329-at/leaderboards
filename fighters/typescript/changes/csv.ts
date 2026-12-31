import Papa from 'papaparse'
import { Dice } from './kit.ts'

const CITIES = ['cairo', 'lima', 'oslo', 'tokyo']

interface Row {
  city: string
  note: string
  amount: string
}

const rows = (dice: Dice, n: number) => Array.from({ length: n }, () => {
  const city = CITIES[dice.roll() >>> 30]
  const quoted = dice.roll() >>> 31
  let note = dice.word()
  if (quoted) note += `, "${dice.word()}"`
  const amount = dice.roll() >>> 20
  return { city, note, amount: dice.roll() >>> 29 === 0 ? 'n/a' : amount }
})

export const csv = (seed: number, n: number) => {
  const text = Papa.unparse(rows(new Dice(seed), n))
  const sums = Object.fromEntries(CITIES.map((city) => [city, 0]))
  const bad = []
  for (const [i, { city, note, amount }] of Papa.parse<Row>(text, { header: true }).data.entries()) {
    if (Number.isNaN(Number(amount))) bad.push(i + 1)
    else sums[city] += Number(amount) + note.length
  }
  return [...CITIES.map((city) => sums[city]), ...bad].reduce((total, n) => (Math.imul(total, 31) + n) | 0, 0)
}

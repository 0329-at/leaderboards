import { expect, test } from 'vitest'
import { load } from '../src/lib/arena'
import { specials } from '../src/lib/bout'
import { createDuel, FULL, IDLE, TICK } from '../src/play/duel'
import type { Duel, Happening, Keys } from '../src/play/duel'
import { createRival, LEVELS } from '../src/play/rival'
import { published } from './page'

const data = load(published())
/** Dice that always roll the same, so a failure can be repeated. */
function dice(seed: number) {
  let s = seed
  return () => {
    s = (s + 0x6D2B79F5) | 0
    let x = Math.imul(s ^ (s >>> 15), 1 | s)
    x = (x + Math.imul(x ^ (x >>> 7), 61 | x)) ^ x
    return ((x ^ (x >>> 14)) >>> 0) / 4294967296
  }
}
const start = (seed = 1, a = 0, b = 1) => createDuel([specials(data.fighters[a]!), specials(data.fighters[b % data.fighters.length]!)], dice(seed))
/** Holds these buttons for a while and collects what happened. */
function hold(duel: Duel, one: Partial<Keys>, two: Partial<Keys>, seconds: number) {
  const news: Happening[] = []
  for (let t = 0; t < seconds; t += TICK) news.push(...duel.step([{ ...IDLE, ...one }, { ...IDLE, ...two }]))
  return news
}
function meet(duel: Duel) {
  while (duel.phase === 'ready') hold(duel, {}, {}, TICK)
  while (duel.gap() > 0.05) hold(duel, { on: true }, { on: true }, TICK)
  hold(duel, {}, {}, 0.05)
}

function match(seed: number, levels: [number, number]) {
  const roll = dice(seed)
  const duel = createDuel([specials(data.fighters[seed % data.fighters.length]!), specials(data.fighters[(seed * 3 + 1) % data.fighters.length]!)], roll)
  const [a, b] = levels.map((l) => createRival(l, roll)) as [ReturnType<typeof createRival>, ReturnType<typeof createRival>]
  const news: Happening[] = []
  let ticks = 0
  while (duel.phase !== 'done') {
    const [p, q] = duel.players
    news.push(...duel.step([a(p, q, duel.gap()), b(q, p, duel.gap())]))
    if (ticks % 7 === 0) {
      for (const n of [0, 1] as const) for (const [ch, v] of Object.entries(duel.pose(n, 7 * TICK))) if (!Number.isFinite(v)) throw new Error(`${ch} is ${v} at ${ticks}`)
      if (duel.gap() < -0.001) throw new Error(`through each other by ${duel.gap()}`)
      if (Math.min(p.x, q.x) < -0.08 || Math.max(p.life, q.life, p.meter, q.meter) > FULL || Math.min(p.life, q.life) < 0) throw new Error('out of bounds')
    }
    if (++ticks > 60 * 60 * 10) throw new Error('never ends')
  }
  return { winner: duel.players[0].wins > duel.players[1].wins ? 0 : 1, news, seconds: ticks / 60 }
}

test('every match ends, inside the ring, with a winner', () => {
  for (let seed = 1; seed <= 30; seed++) {
    const { news } = match(seed, [seed % LEVELS.length, (seed * 2) % LEVELS.length])
    expect(news.filter((h) => h.kind === 'over' && h.match)).toHaveLength(1)
    expect(news.some((h) => h.kind === 'hit')).toBe(true)
  }
})

test('a higher level is harder', () => {
  const beaten = (level: number, by: number) => Array.from({ length: 24 }, (_, i) => match(i + 100, [by, level])).filter((m) => m.winner === 0).length
  expect(beaten(0, 4)).toBeGreaterThan(18)
  expect(beaten(1, 3)).toBeGreaterThan(14)
})

test('punches need to be close, and a guard stops them', () => {
  const far = start()
  while (far.phase === 'ready') hold(far, {}, {}, TICK)
  hold(far, { punch: true }, {}, 0.5)
  expect(far.players[1].life).toBe(FULL)

  const near = start()
  meet(near)
  hold(near, { punch: true }, {}, 0.6)
  expect(near.players[1].life).toBeLessThan(FULL)

  const safe = start()
  meet(safe)
  hold(safe, {}, { back: true }, 0.16)
  expect(hold(safe, { kick: true }, { back: true }, 0.6).some((h) => h.kind === 'block')).toBe(true)
  expect(safe.players[1].life).toBe(FULL)
})

test('a full meter lets every language use its own moves, from anywhere', () => {
  for (const [i, f] of data.fighters.entries()) {
    const names = new Set<string>()
    for (let n = 0; n < specials(f).length; n++) {
      const duel = start(n + 1, i, i + 1)
      while (duel.phase === 'ready') hold(duel, {}, {}, TICK)
      ;(duel.players[0] as { meter: number }).meter = FULL
      const promised = duel.next(0)!.id
      const news = hold(duel, { special: true }, {}, 7)
      const said = news.find((h) => h.kind === 'special')
      expect(said?.kind === 'special' && said.move?.id).toBe(promised)
      expect(duel.players[1].life, `${f.lang} ${promised}`).toBeLessThan(80)
      names.add(promised)
    }
    expect(names.size).toBeGreaterThan(0)
  }
})

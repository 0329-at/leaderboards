/** Who you play against. It gets the same buttons you do and no more: no reading your mind, only quicker hands on higher levels. */
import type { Dice } from '../motion/clip'
import { FULL, IDLE, TICK } from './duel'
import type { Keys, Player } from './duel'

/** From "press anything" to "why did I start this". */
export const LEVELS = [
  { think: 0.52, guard: 0.14, nerve: 0.42, chain: 0.25 },
  { think: 0.42, guard: 0.32, nerve: 0.52, chain: 0.45 },
  { think: 0.33, guard: 0.5, nerve: 0.6, chain: 0.6 },
  { think: 0.23, guard: 0.68, nerve: 0.75, chain: 0.8 },
  { think: 0.15, guard: 0.85, nerve: 0.9, chain: 0.95 },
] as const

type Beat = [keys: Partial<Keys>, seconds: number]

export function createRival(level: number, roll: Dice = Math.random) {
  const { think, guard, nerve, chain } = LEVELS[Math.max(0, Math.min(LEVELS.length - 1, level))]!
  let beats: Beat[] = []
  let left = 0
  let noticed = false
  const tap = (button: 'punch' | 'kick' | 'special', extra: Partial<Keys> = {}): Beat[] => [[{ ...extra, [button]: true }, 0.05], [extra, 0.06]]
  const plan = (...list: Beat[]) => { beats = list; left = beats[0]?.[1] ?? 0 }

  function decide(me: Player, foe: Player, gap: number) {
    const luck = roll()
    const pause = think * (0.6 + roll() * 0.8)
    if (foe.doing === 'end' || me.doing === 'end') return plan([{}, 0.2])
    if (me.meter >= FULL && foe.doing !== 'down' && foe.y < 1 && luck < nerve * 0.5) return plan(...tap('special'), [{}, 0.2])
    if (foe.doing === 'down') return plan([gap < 0.2 ? { back: true } : { on: true }, pause])
    if (gap > 0.28) {
      if (luck < nerve * 0.2) return plan([{ on: true, up: true }, 0.1], [{}, 0.26], ...tap('kick'), [{}, 0.2])
      return plan([luck < 0.35 + nerve * 0.6 ? { on: true } : luck < 0.92 ? {} : { back: true }, pause])
    }
    if (gap > 0.1) {
      if (luck < nerve * 0.45) return plan(...tap('kick'), [{}, pause])
      if (luck < nerve * 0.62) return plan(...tap('kick', { down: true }), [{}, pause])
      return plan([luck < 0.5 + nerve * 0.4 ? { on: true } : { back: true }, pause * 0.8])
    }
    if (luck < 0.25 + nerve * 0.5) {
      const more = roll() < chain ? [...tap('punch'), [{}, 0.08] as Beat, ...tap('punch')] : []
      return plan(...tap('punch'), [{}, 0.1], ...more, [{}, pause])
    }
    if (luck < 0.6 + nerve * 0.3) return plan(...tap('kick', { down: roll() < 0.4 }), [{}, pause])
    return plan([luck < 0.95 ? { back: true } : { back: true, up: true }, pause])
  }

  /** The buttons for this tick. */
  return function press(me: Player, foe: Player, gap: number): Keys {
    const danger = (foe.doing === 'blow' && gap < 0.3) || foe.doing === 'special'
    if (danger && !noticed && roll() < guard) plan([{ back: true, down: foe.blow === 'sweep' }, foe.doing === 'special' ? 1.6 : 0.42])
    noticed = danger
    left -= TICK
    while (left <= 0) {
      beats.shift()
      if (!beats.length) decide(me, foe, gap)
      else left += beats[0]![1]
    }
    return { ...IDLE, ...beats[0]?.[0] }
  }
}

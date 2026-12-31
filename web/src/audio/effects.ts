import { STOPS } from '../motion/moves'
import type { Defense } from '../motion/moves'
import type { Sound } from './spells'

/** One hit of one instrument. Times are seconds from the moment the animation starts. */
export interface Hit { inst: Sound; at?: number; vel?: number; midi?: number; pan?: number }

/**
 * An ordinary blow, timed to the moves on screen. `lands` are the blows in seconds. What a special move adds is in spells.ts.
 * Sparring uses soft gloves and nobody in the crowd reacts, because nothing was won.
 */
export function swing(side: number, scored: boolean, big: boolean, lands: number[]): Hit[] {
  const last = lands.at(-1) ?? 0.33
  return [
    ...lands.flatMap((at, i): Hit[] => [
      { inst: 'swish', at: Math.max(0, at - 0.2), vel: 0.7, midi: i % 3, pan: side * 0.5 },
      { inst: scored ? 'thud' : 'glove', at, midi: i % 3, vel: at === last ? 1 : 0.7, pan: -side * 0.35 },
    ]),
    // The crowd saves its breath for the big ones.
    ...(scored ? [{ inst: 'ooh' as Sound, at: last + 0.09, vel: big ? 1 : 0.35 }] : []),
  ]
}

export const START: Hit[] = [{ inst: 'ring' }, { inst: 'boom', vel: 0.5 }]
/** What each defense sounds like. Times count from the moment the blow would have landed. */
const DEFENSES: Record<Defense, Hit[]> = {
  block: [{ inst: 'pad' }], // forearms up, all leather
  parry: [{ inst: 'clang', vel: 0.8 }, { inst: 'swish', at: 0.05, midi: 2 }], // slapped away
  kneeblock: [{ inst: 'wood' }, { inst: 'pad', at: 0.01, vel: 0.4 }], // shin on knee
  duck: [{ inst: 'whiff', at: -0.1 }], // it goes by overhead
  sway: [{ inst: 'whiff', at: -0.1, vel: 0.5 }, { inst: 'broom', at: -0.04, vel: 0.35 }], // close enough to feel the cloth
  sidestep: [{ inst: 'squeak', at: -0.1 }, { inst: 'swish', at: -0.02, vel: 0.6 }], // rubber soles
  jumpover: [{ inst: 'spring', at: -0.12 }, { inst: 'glove', at: 0.36, vel: 0.5 }], // up, and down again
  matrix: [{ inst: 'slowmo', at: -0.16 }],
  spinaway: [{ inst: 'flutter', at: -0.12 }],
  vanish: [{ inst: 'poof', at: -0.12 }, { inst: 'celesta', at: 0.16, vel: 0.4, midi: 91 }],
}
/** A defense plays where the defender stands. A flurry is dodged once and blocked every time. */
export function defend(lands: { at: number; side: number; defense: Defense }[]): Hit[] {
  return lands.flatMap(({ at, side, defense }, i) => [
    { inst: 'swish' as Sound, at: Math.max(0, at - 0.2), vel: 0.5, midi: i % 3, pan: -side * 0.6 },
    ...(i && !STOPS.includes(defense) && lands[i - 1]!.side === side ? [] : DEFENSES[defense].map((h) => ({ midi: i % 3, ...h, at: Math.max(0, at + (h.at ?? 0)), pan: side * 0.3 }))),
  ])
}
/** What a game played by hand sounds like. These happen right now, not in a moment. */
export const WHOOSH = (side: number): Hit[] => [{ inst: 'swish', vel: 0.55, midi: Math.floor(Math.random() * 3), pan: side * 0.4 }]
export const HOP = (side: number): Hit[] => [{ inst: 'spring', vel: 0.35, pan: side * 0.4 }]
export const STEP = (side: number): Hit[] => [{ inst: 'squeak', vel: 0.3, pan: side * 0.4 }]
export function smack(side: number, power: number, fells: boolean): Hit[] {
  const midi = Math.floor(Math.random() * 3)
  return [
    { inst: power > 0.4 ? 'thud' : 'glove', midi, vel: 0.55 + power * 0.45, pan: -side * 0.3 },
    ...(fells ? [{ inst: 'taiko' as Sound, at: 0.05, vel: 0.6 }, { inst: 'ooh' as Sound, at: 0.1, vel: 0.5 }] : []),
  ]
}

/** The screen goes dark and a name slams in. */
export const SPECIAL: Hit[] = [{ inst: 'rise', vel: 0.9 }, { inst: 'taiko', at: 0.28 }, { inst: 'boom', at: 0.3, vel: 0.6 }, { inst: 'rise', at: 0.95, vel: 0.6 }]
export const WIN: Hit[] = [
  { inst: 'boom' }, { inst: 'gong', vel: 0.7 }, { inst: 'ring', at: 0.05 }, { inst: 'ring', at: 0.3, midi: 1 }, { inst: 'ring', at: 0.55, midi: 2 }, { inst: 'roar', at: 0.18 },
]
export const NO_WINNER: Hit[] = [{ inst: 'ring', vel: 0.7 }, { inst: 'clapping', at: 0.35 }]
export const WALK_ON: Hit[] = [{ inst: 'swish' }, { inst: 'taiko', at: 0.24, vel: 0.55 }]
export const TICK: Hit[] = [{ inst: 'tick' }]
export const KNOCK: Hit[] = [{ inst: 'knock' }]

/** Everything the ring can need, so it is ready before the first bell. */
export const NEEDED: [Sound, number][] = (['tick', 'knock', 'swish', 'thud', 'glove', 'taiko', 'ring', 'clang', 'pad', 'wood', 'whiff'] as Sound[]).flatMap((n) => [0, 1, 2].map((i): [Sound, number] => [n, i]))
  .concat((['boom', 'rise', 'broom', 'ooh', 'clapping', 'gong', 'roar', 'flutter', 'slowmo', 'squeak', 'spring', 'poof'] as Sound[]).map((n) => [n, 0]), [['bell', 57], ['celesta', 84], ['celesta', 91]])

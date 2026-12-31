import type { Name } from './instruments'
import type { Track } from './tracks'

export interface Tune { at: number; inst: Name; midi: number; len: number; vel: number }

const RHYTHMS = [[3, 1, 2, 2, 2, 6], [2, 2, 1, 1, 2, 8], [1, 1, 2, 4, 2, 6], [3, 3, 2, 1, 1, 6], [4, 1, 1, 2, 2, 6]]

/**
 * Every language has its own six-note tune, worked out from its id.
 * The stage decides the key and which player gets it.
 */
export function theme(id: string, song: Track): Tune[] {
  let h = 2166136261
  for (const c of id) h = Math.imul(h ^ c.codePointAt(0)!, 16777619) >>> 0
  const pick = (n: number) => {
    h = (Math.imul(h ^ (h >>> 13), 1540483477) >>> 0) ^ (h >>> 7)
    return (h >>> 0) % n
  }
  const rhythm = RHYTHMS[pick(RHYTHMS.length)]!
  const inst = song.leads[pick(song.leads.length)]!
  const top = song.scale.length - 1
  let spot = pick(3)
  let at = 0
  return rhythm.map((len, i) => {
    // It climbs more than it falls and ends high, so it sounds like an entrance.
    if (i) spot = i === rhythm.length - 1 ? top - pick(2) * 2 : Math.min(top, Math.max(0, spot + [1, 2, 3, -1, -2, 1][pick(6)]!))
    const note = { at, inst, midi: song.scale[spot]!, len, vel: i === rhythm.length - 1 ? 1 : 0.85 }
    at += len
    return note
  })
}

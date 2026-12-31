import { chord, hits, hot, line, midi, up } from '../score'
import type { Note, Song } from '../score'
import { TRACKS } from '../../src/audio/tracks'

/** Twelve quick steps to the bar. A choir, a wall of strings and a very big hill. */
const on = (root: string, notes: string) => ({ root: midi(root), notes: notes.split(' ').map(midi) })
const Fm = on('F2', 'F3 Ab3 C4'), Db = on('C#2', 'F3 Ab3 Db4'), Ab = on('G#1', 'Eb3 Ab3 C4'), Eb = on('D#2', 'Eb3 G3 Bb3'), Bbm = on('A#1', 'F3 Bb3 Db4'), C = on('C2', 'E3 G3 C4')
const CLIMB = [Fm, Db, Ab, Eb, Fm, Db, Bbm, C]
const SUMMIT = [Ab, on('G1', 'Eb3 G3 Bb3'), Fm, Db, Bbm, on('C2', 'F3 Ab3 C4'), Db, C]
const HORNS = ['F4:6 C5:3 Ab4:3', 'Bb4:3 Ab4:3 F4:6', 'Eb4:3 Ab4:3 C5:6', 'Bb4:6 G4:3 Bb4:3', 'C5:6 F5:3 Eb5:3', 'Db5:6 Ab4:3 Db5:3', 'C5:3 Db5:3 F5:6', 'E5:6 G5:3 E5:3']
const CHOIR = ['Eb5:9 C5:3', 'Bb4:6 Eb5:6', 'Ab5:6 G5:3 F5:3', 'F5:9 Db5:3', 'Db5:6 F5:3 Bb5:3', 'Ab5:6 C5:6', 'F5:3 Eb5:3 Db5:3 F5:3', 'E5:6 G5:6']
const CAROL = ['C5:2 F5:1 G5:2 Ab5:1 G5:3 F5:3', 'Db5:2 F5:1 Ab5:3 F5:6', 'C5:2 Eb5:1 Ab5:2 Bb5:1 C6:3 Ab5:3', 'Bb5:3 G5:3 Eb5:6', 'F5:2 G5:1 Ab5:2 C6:1 Bb5:3 Ab5:3', 'F5:2 Ab5:1 Db6:3 C6:3 Ab5:3', 'Bb5:2 Ab5:1 F5:3 Db5:6', 'E5:3 G5:3 C6:6']

/** Low strings run through the chord and never stop. */
const run = ({ root, notes }: typeof Fm, vel: number): Note[] =>
  [0, 1, 2, 0, 2, 1, 0, 1, 2, 1, 2, 1].map((pick, at) => ({ at, inst: 'cello', midi: at % 6 === 0 ? root + 12 : notes[pick]!, len: 0.9, vel: vel * (at % 3 ? 0.7 : 1) }))

export const snow: Song = {
  ...TRACKS[3], swing: 0,
  room: { secs: 3.4, bright: 0.45 },
  bar(n) {
    const i = n % 8
    if (n < 8) {
      const c = CLIMB[i]!
      return [
        ...run(c, 0.95), ...line('brass', HORNS[i]!, 1), ...(i > 3 ? up(line('strings', HORNS[i]!, 0.6), 12) : []), ...chord('hum', c.notes, 'x', 11.8, 0.7),
 ...hits('timpani', i % 2 ? 'x.....x.xx.x' : 'X.....o.....', 0.9, c.root + 12), ...hits('sleigh', 'xooxooxooxoo', 0.8), ...hits('taiko', 'x.....o.....', 0.7),
        ...hot(hits('snare', 'xooxooxooxxx', 0.6)), ...hot(hits('taiko', '...x..x..x.x', 0.9)), ...(i % 4 === 0 ? line('bell', 'F4:12', 0.8) : []),
      ]
    }
    if (n < 16) {
      const c = SUMMIT[i]!
      return [
        ...run(c, 1), ...line('choir', CHOIR[i]!, 1), ...up(line('strings', CHOIR[i]!, 0.8), 12), ...chord('brass', c.notes.map((x) => x + 12), 'x.....x.....', 5, 0.7),
 ...chord('choir', c.notes.slice(1), 'x', 11.8, 0.5), ...hits('timpani', 'X..x..X..xxx', 0.95, c.root + 12), ...hits('taiko', 'X.....x..x..'),
        ...hits('snare', 'x..xoox..xox', 0.5), ...hits('sleigh', 'x..x..x..x..'), ...(i % 2 ? [] : hits('crash', 'x')),
        ...hot(chord('guitar', [c.root], 'x.....x.....', 5.8, 0.8)), ...hot(chord('chug', [c.root + 12], 'x.xx.xx.xx.x', 0.8, 0.8)), ...(i % 4 === 0 ? line('bell', 'Ab4:12', 0.9) : []),
      ]
    }
    // The wind drops. A music box, then the drums come back up the slope.
    const c = CLIMB[i]!
    return [
      ...line('celesta', CAROL[i]!, 0.95), ...hits('sleigh', 'x..o..x..o..', 0.8), ...(i > 1 ? chord('hum', c.notes, 'x', 11.8, 0.8) : []),
      ...(i > 3 ? [...run(c, 0.4 + (i - 3) * 0.13), ...line('flute', HORNS[i]!, 0.6)] : []), ...hits('timpani', i > 5 ? 'x..x..x.xxxx' : i > 3 ? 'o.....o.....' : '', 0.4 + i * 0.08, c.root + 12),
      ...(i === 7 ? [...hits('snare', 'oooooxxxxXXX', 0.8), ...hits('rise', '......X')] : []),
    ]
  },
}

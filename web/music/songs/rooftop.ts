import { chord, hits, hot, line, midi, up } from '../score'
import type { Note, Song } from '../score'
import { TRACKS } from '../../src/audio/tracks'

/** Slap bass and brass at two in the morning. */
interface Chord { root: string; fifth: number; seventh: number; notes: number[] }
const on = (root: string, notes: string, fifth = 7, seventh = 10): Chord => ({ root, fifth, seventh, notes: notes.split(' ').map(midi) })
const Em9 = on('E2', 'G3 B3 D4 F#4')
const C = on('C2', 'G3 B3 D4 E4', 7, 11)
const B7 = on('B1', 'A3 D#4 F#4 G4')
const A13 = on('A1', 'G3 C#4 F#4 B4')

const HEAD = [Em9, Em9, C, B7, Em9, A13, C, B7]
const BRIDGE = [on('A1', 'G3 C4 E4 B4'), on('D2', 'F#3 C4 E4 B4'), on('G1', 'F#3 B3 D4 A4', 7, 11), C, on('F#1', 'A3 C4 E4 A4', 6), B7, Em9, on('E2', 'G#3 D4 G4 B4')]

const TUNE = [
  'B4:3 D5:3 E5:4 .:2 G5:2 F#5:2', 'E5:3 D5:3 B4:6 .:4', 'C5:3 E5:3 G5:4 B5:2 A5:2 G5:2', 'F#5:3 D#5:3 B4:4 A4:2 G4:2 F#4:2',
  'G4:2 B4:2 D5:2 E5:4 .:2 E5:2 F#5:2', 'G5:3 F#5:3 E5:4 C#5:6', 'E5:3 D5:3 C5:4 B4:3 G4:3', 'A4:3 B4:3 D#5:4 F#5:6',
]
const CHASE = [
  'E5:6 C5:2 B4:2 A4:6', 'F#5:6 D5:2 C5:2 B4:6', 'B5:6 A5:2 G5:2 F#5:2 D5:4', 'G5:8 E5:4 B4:4',
  'A5:6 G5:2 E5:4 C5:4', 'D#5:4 F#5:4 A5:4 C6:4', 'B5:12 .:4', '.:4 G5:1 .:1 G5:1 .:1 E5:4 D5:2 B4:2',
]
const RIFF = ['E2:2 .:1 E2:1 G2:2 A2:1 Bb2:1 B2:2 .:2 D3:2 B2:2', 'E2:2 .:1 E2:1 G2:2 A2:1 Bb2:1 A2:2 G2:2 E2:2 D2:2']
const SLAP = ['r:2 .:1 r:1 o:1 .:1 f:1 s:1 .:2 r:2 o:1 s:1 f:1 .:1', 'r:1 .:1 r:1 o:1 .:2 r:1 .:1 s:2 o:1 .:1 f:1 o:1 s:1 f:1']

function bass(c: Chord, n: number): Note[] {
  const r = midi(c.root)
  return line('slap', SLAP[n % 2]!, 0.85, 0, { r, o: r + 12, f: r + c.fifth, s: r + c.seventh })
}

function kit(n: number): Note[] {
  const fill = n % 4 === 3
  return [
    ...hits('kick', n % 2 ? 'x..x....x.xo..x.' : 'X..x....x.x.....'),
    ...hits('snare', fill ? '....X..o.x.xoxXx' : '....X..o.o..X..o', 0.9),
    ...hits('hat', 'xoxxxoxoxoxxxoxo', 0.9),
    ...hot(hits('ride', 'X.x.X.x.X.x.X.x.')),
    ...hot(hits('kick', '..x.....x......x', 0.8)),
    ...(n % 8 === 0 ? hits('crash', 'x') : []),
    ...(fill ? hits('tom', '........o.x..x.X') : []),
  ]
}

export const rooftop: Song = {
  ...TRACKS[0], swing: 0.2,
  room: { secs: 1.3, bright: 0.6 },
  bar(n) {
    const i = n % 8
    // The last eight bars are the first eight again, but the sax takes the tune and the brass stops being polite.
    if (n < 8 || n >= 24) {
      const last = n >= 24
      const c = HEAD[i]!
      return [
        ...kit(n), ...bass(c, n), ...chord('clav', c.notes.slice(1), 'o.x.oxo.x.oxo.xo', 0.6, 0.75),
        ...line(last ? 'flute' : 'vibes', TUNE[i]!, 0.9),
        ...(i % 4 === 3 ? chord('brass', c.notes, '..........x.....', 5, 0.75) : chord('brass', c.notes, i % 2 ? '......x..x......' : last ? '...x..x.......x.' : '...x............', 1.2, 0.7)),
        ...(last ? chord('strings', c.notes.slice(1), 'x', 15.5, 0.6) : []),
        ...hot(chord('chug', [midi(c.root) + 12], 'x.xxx.xxx.xxx.xx', 0.8, 0.8)),
      ]
    }
    if (n < 16) {
      const c = BRIDGE[i]!
      return [
        ...kit(n), ...bass(c, n + 1), ...chord('clav', c.notes.slice(1), 'oxo.x.oxo.x.xoxo', 0.6, 0.65),
        ...line('brass', CHASE[i]!, 1), ...up(line('brass', CHASE[i]!, 0.6), -12),
        ...chord('strings', c.notes.slice(1), 'x', 15.5, 0.55),
        ...hot(line('guitar', `${c.root}:16`, 0.8)), ...hot(up(line('vibes', CHASE[i]!, 0.6), 12)),
      ]
    }
    // Everybody on one riff, then the drums get the roof to themselves.
    const riff = RIFF[i % 2]!
    if (i < 4) return [...up(line('slap', riff, 1), i === 2 ? 5 : 0), ...up(line('brass', riff, 0.75), i === 2 ? 17 : 12), ...line('guitar', riff, 0.6).map((x) => ({ ...x, midi: x.midi + (i === 2 ? 5 : 0) })), ...hits('kick', 'X.......x.x.....'), ...hits('clap', '........X......o'), ...hits('hat', 'x.x.x.x.x.x.x.xx', 0.8)]
    if (i < 6) return [...kit(n), ...hits('tom', 'x.oxo.x.xxo.x.xX', 0.9), ...line('slap', 'E2:2 .:6 D2:1 .:1 E2:2 .:4', 0.9), ...hits('clap', '....x..x....x.x.', 0.7), ...hits('shime', 'x.xxo.xxx.xxoxxx', 0.6)]
    return [
      ...hits('snare', i === 6 ? 'o.o.o.o.x.x.x.x.' : 'xoxoxxxxxxxxXXXX', 0.8), ...hits('kick', 'x...x...x...x...'),
      ...line('brass', i === 6 ? 'B3+F#4:4 C4+G4:4 C#4+G#4:4 D4+A4:4' : 'D#4+A4:4 E4+B4:4 F4+C5:4 F#4+D#5:4', 0.85),
      ...line('slap', i === 6 ? 'B1:4 C2:4 C#2:4 D2:4' : 'D#2:4 E2:4 F2:4 B1:4', 0.9), ...(i === 7 ? hits('rise', '......X.') : []),
    ]
  },
}

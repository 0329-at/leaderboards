import { chord, hits, hot, line, midi, up } from '../score'
import type { Note, Song } from '../score'
import { TRACKS } from '../../src/audio/tracks'

/** Ten beats to the bar, counted 3 3 2 2. Koto and bamboo against big drums and a loud guitar. */
const ROOTS = ['D2', 'D2', 'Eb2', 'D2', 'Bb1', 'G1', 'Eb2', 'D2']
const KOTO = [
  'D4:2 A4:2 Eb5:2 D5:2 A4:2 G4:2 Bb4:2 A4:2 G4:1 Eb4:1 D4:2', 'D4:2 G4:2 A4:2 D5:2 Eb5:2 D5:2 A4:1 Bb4:1 A4:2 G4:2 Eb4:2',
]
const BREATH = [
  'A4:12 Bb4:4 A4:4', 'G4:6 Eb4:6 D4:8', 'D4:6 G4:6 A4:8', 'Bb4:12 A4:8', 'D5:12 Eb5:4 D5:4', 'Bb4:6 A4:6 G4:8', 'A4:6 G4:6 Eb4:8', 'D4:16 .:4',
]
const CHARGE = [
  'D5:6 A4:6 Bb4:4 A4:4', 'G4:6 A4:6 D4:8', 'Eb5:6 D5:6 Bb4:4 G4:4', 'A4:12 D5:8', 'F5:6 D5:6 Bb4:4 D5:4', 'G5:6 F5:6 D5:4 Bb4:4', 'Eb5:6 D5:6 Eb5:4 G5:4', 'A5:14 .:6',
]
const FLURRY = ['D5:1 Eb5:1 D5:1 A4:1 G4:2 A4:1 Bb4:1 A4:1 G4:1 Eb4:2 D4:1 Eb4:1 G4:1 A4:1 D5:4', 'A4:1 D5:1 A4:1 G4:1 Eb4:2 G4:1 A4:1 G4:1 Eb4:1 D4:2 A3:1 D4:1 Eb4:1 G4:1 A4:4']

function drums(n: number, big: boolean): Note[] {
  return [
    ...hits('taiko', n % 4 === 3 ? 'X...x.X...x.X.x.XxXx' : 'X.....X..o..X...x...', big ? 1 : 0.8),
    ...hits('shime', n % 2 ? 'x.oox.x.oox.x.oxx.xx' : 'x.oxo.x.oxo.x.ox.xox', 0.85),
    ...hot(hits('taiko', '..o.o...x.o...x...o.', 0.8)), ...hot(hits('clap', '......x.....x...x...', 0.6)),
    ...hits('relay', '............x.......', 0.6),
  ]
}

export const dojo: Song = {
  ...TRACKS[1], swing: 0,
  room: { secs: 2.4, bright: 0.35 },
  bar(n) {
    const i = n % 8
    const root = midi(ROOTS[i]!)
    if (n < 8) return [
      ...drums(n, false), ...line('koto', KOTO[n % 2]!, 0.8), ...line('flute', BREATH[i]!, 0.95),
      ...chord('cello', [root + 12], 'x.....x.....x...x...', 3, 0.8), ...(i % 4 === 0 ? hits('gong', 'o') : []), ...(i === 3 || i === 7 ? hits('yo', '................x...') : []),
      ...(i > 3 ? line('shamisen', FLURRY[n % 2]!, 0.55) : []), ...hot(chord('chug', [root + 12], 'X.xxx.X.xxx.X.xxX.xx', 0.8, 0.9)),
    ]
    if (n < 16) return [
      ...drums(n, true), ...line('brass', CHARGE[i]!, 0.95), ...up(line('strings', CHARGE[i]!, 0.7), 12),
      ...line('guitar', `${ROOTS[i]!}:12 ${ROOTS[i]!}:8`, 0.75), ...chord('chug', [root + 12], '..xxx...xxx...xx..xx', 0.8, 0.8),
      ...line('shamisen', FLURRY[(n + 1) % 2]!, 0.7), ...hot(chord('choir', [root + 24, root + 31], 'x', 19, 0.7)),
      ...hits('yo', i % 2 ? '..................x.' : '', 0.9), ...(i % 4 === 0 ? hits('crash', 'X') : []),
    ]
    // The drummers take over. The bamboo answers from far away.
    return [
      ...hits('taiko', ['X.x.x.X.x.x.X.x.X.x.', 'X..x..X..x..X.xxX.xx', 'XxoxxoXxoxxoXxxxXxxx', 'X.....X.....X...X...'][i % 4]!),
      ...hits('tom', i % 2 ? '..x.x...x.x...x...x.' : '....................', 0.8), ...hits('shime', i < 4 ? 'o.ooo.o.ooo.o.ooo.oo' : 'xooxooxooxooxoooxooo', 0.9),
      ...hits('yo', i % 2 ? '......x.............' : '............x.......', 0.9),
      ...(i > 1 ? up(line('flute', BREATH[(i + 4) % 8]!, 0.6), 12) : []), ...(i > 3 ? line('koto', KOTO[i % 2]!, 0.6 + i * 0.04) : []),
      ...(i === 7 ? [...hits('rise', '..............X'), ...chord('brass', [50, 57, 62], '............x...x...', 3, 0.8)] : []),
    ]
  },
}

import { chord, hits, hot, line, midi, up } from '../score'
import type { Note, Song } from '../score'
import { TRACKS } from '../../src/audio/tracks'

/**
 * Seven beats to the bar, and the tune is a hex dump: D E A D B E E F.
 * The bass spells the same word eight times slower, one letter a bar.
 * CAFE gives the chords of the second half, FACADE sits on top, and C0FFEE is the break (0 is a rest).
 */
const WORD = ['D', 'E', 'A', 'D', 'B', 'E', 'E', 'F']
const DUMP = 'D4:2 E4:2 A4:2 D5:2 B4:2 E4:1 E4:1 F4:2'
const COFFEE = 'C5:3 .:1 F5:2 F5:2 E5:3 E5:3'
const CAFE: [root: string, notes: string][] = [['C2', 'C4 E4 G4'], ['A1', 'C4 E4 A4'], ['F1', 'C4 F4 A4'], ['E2', 'B3 E4 G4']]
const FACADE = ['C5:8 A4:6', 'F5:8 E5:6', 'F4:4 A4:4 C5:6', 'A4:4 D5:4 E5:6', 'C5:4 A5:4 F5:6', 'E5:14', 'B4:4 E5:4 D5:6', 'E5:8 B4:6']

/** 0xDEADBEEF in binary runs across the bar lines. Ones tick a relay, zeros kick. */
const BITS = (0xdeadbeef).toString(2)
const bits = (n: number, want: string, mark: string) => Array.from({ length: 14 }, (_, i) => (BITS[(n * 14 + i) % 32] === want ? mark : '.')).join('')

function rack(n: number): Note[] {
  return [
    ...hits('relay', bits(n, '1', 'x')), ...hits('kick', bits(n, '0', 'x'), 0.85), ...hits('kick', 'X'),
    ...hits('snare', n % 4 === 3 ? '........X.xoxX' : '........X.....', 0.95), ...hits('disk', n % 2 ? '..........x...' : '....x.........'),
    ...hot(hits('hat', 'XoxoXoxoXoxoxo')), ...hot(hits('clap', '....x.......x.', 0.7)), ...(n % 8 === 0 ? hits('crash', 'x') : []),
  ]
}
const growl = (root: number, vel = 0.9): Note[] => [
  { at: 0, inst: 'growl', midi: root, len: 3, vel }, { at: 4, inst: 'growl', midi: root, len: 1, vel }, { at: 5.5, inst: 'growl', midi: root + 12, len: 1, vel: vel * 0.8 },
  { at: 8, inst: 'growl', midi: root, len: 3.5, vel }, { at: 12, inst: 'growl', midi: root + 7, len: 1.6, vel: vel * 0.8 },
]

export const datacenter: Song = {
  ...TRACKS[2], swing: 0,
  room: { secs: 1.7, bright: 0.85 },
  bar(n) {
    const i = n % 8
    const drone = n % 2 ? [] : hits('fan', 'x', 0.8, 38).map((x) => ({ ...x, len: 28 }))
    // The last eight bars repeat the first, with the choir reading the word aloud.
    if (n < 8 || n >= 24) {
      const root = midi(`${WORD[i]!}${'AB'.includes(WORD[i]!) ? 1 : 2}`)
      return [
        ...rack(n), ...drone, ...growl(root), ...line('piano', DUMP, 0.9),
        ...(n >= 24 ? [...up(line('celesta', DUMP, 0.6), 12), ...chord('choir', [root + 24, root + 36], 'x', 13.5, 0.75)] : []),
        ...(i % 2 ? line('modem', '.:10 D5:1 A5:1 E5:1 B5:1', 0.7) : []), ...hot(chord('chug', [root + 12], 'X.xxX.xxX.xxXx', 0.8, 0.9)),
      ]
    }
    if (n < 16) {
      const [root, notes] = CAFE[i >> 1]!
      const above = notes.split(' ').map(midi)
      return [
        ...rack(n), ...growl(midi(root)), ...line('brass', FACADE[i]!, 1), ...up(line('strings', FACADE[i]!, 0.7), 12),
        ...chord('choir', above, 'x', 13.8, 0.65), ...line('piano', DUMP, 0.5), ...chord('chug', [midi(root) + 12], 'x..xx..xx..xx.', 0.8, 0.75),
        ...hot(line('guitar', `${root}:8 ${root}:6`, 0.8)), ...(i % 4 === 0 ? hits('gong', 'o') : []),
      ]
    }
    return [
      ...drone, ...line('celesta', COFFEE, 0.85), ...(i > 1 ? up(line('piano', COFFEE, 0.6), -12) : []), ...hits('relay', bits(n, '1', 'o')),
      ...(i % 2 ? hits('disk', 'x...x..x..x...') : line('modem', 'C5:1 F5:1 F5:1 E5:1 E5:1 .:9', 0.8)),
      ...(i > 3 ? [...hits('kick', 'X.....x.X.....'), ...chord('hum', [midi(CAFE[i - 4]![0]) + 24], 'x', 13.8, 0.9)] : []),
      ...(i === 7 ? [...hits('snare', 'oooooxxxxxXXXX', 0.8), ...hits('rise', '......X')] : []),
    ]
  },
}

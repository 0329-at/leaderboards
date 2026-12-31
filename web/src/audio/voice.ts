import type { Balloon } from '../lib/types'
import type { Hit } from './effects'
import type { Sound } from './spells'

const VOWELS = ['a', 'o', 'u', 'i'] as const
type Vowel = (typeof VOWELS)[number]
const HEARD: Record<string, Vowel> = { a: 'a', e: 'i', i: 'i', o: 'o', u: 'u', y: 'i' }
const THROATS = ['chirp', 'reed', 'hum'] as const
/** Nobody listens to a speech. After this many syllables they get the idea. */
const ENOUGH = 26

interface Syllable { vowel: Vowel; letter: number; pause: number }

/** Cuts a line into syllables in any script: around the vowels where there are any, or one per sign. `pause` is the silence after it, in beats. */
export function syllables(line: string): Syllable[] {
  const out: Syllable[] = []
  for (const [part] of line.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '').matchAll(/[\p{L}\p{N}]+|[^\p{L}\p{N}]+/gu)) {
    if (!/[\p{L}\p{N}]/u.test(part)) {
      const last = out.at(-1)
      if (last) last.pause = /[.…。!?！？]/u.test(part) ? 2.4 : /[,;:、，–—]/u.test(part) ? 1.5 : 0.4
      continue
    }
    const groups = /[a-z]/.test(part) ? part.match(/[aeiouy]+/g) ?? [part] : [...part]
    for (const g of groups) {
      const letter = g.codePointAt(0)!
      out.push({ vowel: HEARD[g[0]!] ?? VOWELS[letter % 4]!, letter, pause: 0 })
    }
  }
  return out.slice(0, ENOUGH)
}

/** Every language has a voice of its own. It follows from its name, so a new one needs no set-up. */
export function voice(lang: string) {
  let n = 2166136261
  for (const c of lang) n = Math.imul(n ^ c.charCodeAt(0), 16777619)
  n = (n ^ (n >>> 15)) >>> 0
  // Spread the high bits across the same 82–109 ms range. Four speeds
  // gave fighters with a shared throat and pitch only four distinct voices.
  const pace = (n >>> 9) / 0x7fffff
  return { throat: THROATS[n % 3]!, midi: 52 + (n >>> 4) % 9 * 3, beat: 0.082 + pace * 0.027 }
}

/** Make-believe talking, one blip per syllable, spoken the way the balloon looks. Where it comes from is up to the engine. */
export function babble(line: string, lang: string, balloon: Balloon | null): Hit[] {
  const { throat, midi, beat } = voice(lang)
  const how = balloon?.letters
  const all = syllables(line)
  const asks = /[?？]\s*$/u.test(line)
  const [vel, lift, pace] = how === 'loud' ? [1, 4, 0.9] : how === 'quiet' ? [0.5, -3, 1.25] : [0.75, 0, 1]
  let at = 0.08
  return all.map(({ vowel, letter, pause }, i): Hit => {
    const left = all.length - 1 - i
    const end = asks ? [7, 3][left] ?? 0 : [-3, -1][left] ?? 0
    const inst: Sound = how === 'code' ? 'bleep' : balloon?.tail === 'none' && how === 'quiet' ? `whisper-${vowel}` : `${throat}-${vowel}`
    const hit = { inst, at, midi: midi + lift + letter * 7 % 5 - 2 + end, vel: vel * (i % 3 ? 0.85 : 1) }
    at += beat * pace * (1 + pause)
    return hit
  })
}

import type { ArenaData, Fighter, RawData, Unit, Verdict } from './types'
import type { Corner } from './types'
import { count, decimal, say, t } from './words'

const SHELF = 6
/** The radar centre is two full wins behind the best. */
const SPAN = 2

export function load(raw: RawData): ArenaData {
  const teams = raw.fighters.map(({ skins, ...language }) => skins.map((skin): Fighter => (
    { ...language, id: skin.id, lang: language.id, own: language.color, skin, loads: skin.loads ?? null })))
  const skins = teams.flat()
  const best = raw.axes.map((_, i) => {
    const all = skins.flatMap((f) => f.loads?.[i] ?? [])
    return all.length ? Math.min(...all) : null
  })
  return { ...raw, fighters: teams.map((team) => team[0]!), skins, best }
}

export const isBlank = (f: Fighter) => !f.loads
export const other = (corner: Corner): Corner => (corner === 0 ? 1 : 0)
/** "c-clang" is that skin. "c" is the language in its best one. */
export const find = (data: ArenaData, id: string | null) => data.skins.find((f) => f.id === id) ?? data.fighters.find((f) => f.lang === id) ?? null
/** Its special moves, in the reader's language. */
/** How a skin runs its code, in the reader's language. */
export const howOf = ({ skin }: Fighter) => say(`how.${skin.id}`, skin.how)
export const kitOf = ({ lang, moves }: Fighter) => Object.entries(moves).map(([id, m]) => ({ id, icon: m.icon, script: m.script, fx: m.fx, name: say(`move.${lang}.${id}`, m.name), feature: say(`move.${lang}.${id}.feature`, m.feature) }))
export const team = (data: ArenaData, f: Fighter) => data.skins.filter((g) => g.lang === f.lang)
/** Two skins of one language go by the name of the skin. */
export const called = (f: Fighter, rival: Fighter) => (f.lang === rival.lang ? f.skin.name : f.name)

/** 1 for the top of the ladder, 0 when not ranked. */
export const place = (data: ArenaData, f: Fighter) => data.ladder.findIndex((r) => r.id === f.lang) + 1
export const beltsOf = (data: ArenaData, f: Fighter) => data.axes.map((axis, i) => ({ axis, i })).filter(({ i }) => find(data, data.holders[i] ?? '')?.lang === f.lang)
export const standing = (data: ArenaData, f: Fighter) => (place(data, f) ? `#${place(data, f)}` : t('roster.unranked'))

export function shown(value: number, unit: Unit): string {
  if (unit === 'x') return `${decimal(value, 2)}×`
  if (unit === 'tokens') return t('unit.tokens', { n: count(Math.round(value)) })
  if (unit === 'ms' && value >= 1000) return `${decimal(value / 1000, 1)} s`
  return `${decimal(value, value >= 100 ? 0 : value >= 1 ? 1 : 2)} ${unit}`
}

/** One number for a whole stat: the average of like with like, otherwise its first part. */
export function headline(data: ArenaData, f: Fighter, axis: number): string {
  const { parts } = data.axes[axis]!
  const values = f.skin.parts?.[axis]
  if (!values) return f.loads ? '–' : '?'
  const alike = parts.every((p) => p.unit === parts[0]!.unit)
  return shown(alike ? Math.exp(values.reduce((sum, v) => sum + Math.log(v), 0) / values.length) : values[0]!, parts[0]!.unit)
}

/** 1 is the best measured fighter, 0.05 the floor. */
export function reach(data: ArenaData, value: number | null | undefined, axis: number): number {
  if (value === null || value === undefined) return 0
  return Math.min(1, Math.max(0.05, 1 - (value - (data.best[axis] ?? value)) / SPAN))
}

/** The season's paired evidence for one round. */
export function verdict(data: ArenaData, a: Fighter, b: Fighter, axis: number): Verdict {
  const x = data.real.indexOf(a.id)
  const y = data.real.indexOf(b.id)
  if (x < 0 || y < 0 || x === y) return '='
  const [low, high] = x < y ? [x, y] : [y, x]
  const pair = (low * (2 * data.real.length - low - 1)) / 2 + high - low - 1
  const v = (data.verdicts[pair * data.axes.length + axis] ?? '=') as Verdict
  if (x < y || v === '=') return v
  return v === 'a' ? 'b' : 'a'
}

/** How many times apart two loads are. */
export function times(data: ArenaData, a: number, b: number, axis: number): number {
  const { parts } = data.axes[axis]!
  return Math.exp((Math.abs(a - b) * parts.reduce((sum, p) => sum + Math.log(p.full), 0)) / parts.length)
}
export const ratio = (n: number) => `${n >= 10 ? count(Math.round(n)) : decimal(n, n < 1.1 ? 2 : 1)}×`
export const margin = (data: ArenaData, a: Fighter, b: Fighter, axis: number) => ratio(times(data, a.loads![axis]!, b.loads![axis]!, axis))

/** Everybody measured in one round, best first. The holder leads even when a median ties. */
export function field(data: ArenaData, axis: number, fighters = data.fighters) {
  const holder = find(data, data.holders[axis] ?? '')
  // The champion may be a skin that is not its language's best overall.
  const rows = fighters.map((f) => (holder?.lang === f.lang ? holder : f)).filter((f) => typeof f.loads?.[axis] === 'number')
    .toSorted((a, b) => Number(b === holder) - Number(a === holder) || a.loads![axis]! - b.loads![axis]!)
  return { holder: rows.includes(holder!) ? holder : null, rows }
}

/** What everybody but the first one manages in a stat, on average. Loads are logarithms, so this is the geometric mean. */
export const average = (rows: Fighter[], axis: number) => rows.slice(1).reduce((sum, f) => sum + f.loads![axis]!, 0) / Math.max(1, rows.length - 1)

/** Next to each other on the ladder means a close fight. Then the top against the bottom, and a language against itself. */
export function shelf(data: ArenaData): [Fighter, Fighter][] {
  const real = data.ladder.map((r) => find(data, r.skin)!)
  const bouts: [Fighter, Fighter][] = []
  for (let i = 0; i + 1 < real.length && bouts.length < SHELF - 2; i += 2) bouts.push([real[i]!, real[i + 1]!])
  if (real.length > 2) bouts.push([real[0]!, real.at(-1)!])
  for (const f of real) {
    const [one, two] = team(data, f).filter((g) => g.loads)
    if (one && two) bouts.push([one, two])
  }
  return bouts.slice(0, SHELF)
}

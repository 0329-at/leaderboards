import { called } from './arena'
import type { ArenaData, Balloon, Corner, Fighter, Mood } from './types'
import { talk } from './words'

type Dice = () => number
const pick = <T>(list: readonly T[], roll: Dice) => list[Math.floor(roll() * list.length)]!

/** A language's own choice if it made one, otherwise anything goes. */
export const entrance = (data: ArenaData, f: Fighter, roll: Dice = Math.random) => f.show?.entrance ?? pick(data.show.entrances, roll)
export const victory = (data: ArenaData, f: Fighter, roll: Dice = Math.random) => f.show?.victory ?? pick(data.show.victories, roll)
export const defeat = (data: ArenaData, f: Fighter, roll: Dice = Math.random) => f.show?.defeat ?? pick(data.show.defeats, roll)

/** The balloon for a line. What it says comes first, then the mood. */
export function balloon({ show }: ArenaData, line: string, mood: Mood, roll: Dice = Math.random): Balloon {
  const { styles, moods, content } = show.balloons
  const rule = content.find(({ when }) => new RegExp(when).test(line))
  return styles[rule?.style ?? pick(moods[mood], roll)]!
}

const pair = (a: Fighter, b: Fighter) => [a.lang, b.lang].toSorted().join('+')
/** Lines that only these two have for each other. */
function rivalry(data: ArenaData, me: Fighter, them: Fighter, mood: Mood | 'meet'): string[] {
  const key = pair(me, them)
  return talk(`talk.${key}.${me.lang}.${mood}`, data.show.rivals[key]?.[me.lang]?.[mood]) ?? []
}
const named = (line: string, me: Fighter, them: Fighter) => line.replaceAll('{me}', called(me, them)).replaceAll('{them}', called(them, me))

/** Two that have history: who opens, what they say, and what comes back. Null for everybody else. */
export function meeting(data: ArenaData, picks: readonly [Fighter, Fighter], said: string[] = [], roll: Dice = Math.random): { first: Corner; lines: [string, string] } | null {
  const opener = Object.keys(data.show.rivals[pair(...picks)] ?? {})[0]
  if (!opener || picks[0].lang === picks[1].lang) return null
  const first: Corner = picks[0].lang === opener ? 0 : 1
  const [me, them] = first ? [picks[1], picks[0]] : picks
  const [calls, answers] = [rivalry(data, me, them, 'meet'), rivalry(data, them, me, 'meet')]
  const all = calls.map((line, i) => [line, answers[i]] as const).filter((x): x is [string, string] => !!x[1])
  if (!all.length) return null
  const fresh = all.filter(([line]) => !said.includes(line))
  const [line, answer] = pick(fresh.length ? fresh : all, roll)
  said.push(line)
  return { first, lines: [named(line, me, them), named(answer, them, me)] }
}

/** Something to say. Old rivals get personal. Languages with their own lines use them about half the time. Nothing in `said` comes up again. */
export function quip(data: ArenaData, me: Fighter, them: Fighter, mood: Mood, said: string[] = [], roll: Dice = Math.random): string {
  const fresh = (lines: string[] = []) => lines.filter((line) => !said.includes(line))
  const own = fresh(talk(`talk.${me.lang}.${mood}`, me.show?.[mood]))
  const anyone = talk(`talk.${mood}`, data.show.anyone[mood]) ?? data.show.anyone[mood]!
  const all = fresh(anyone)
  const personal = fresh(rivalry(data, me, them, mood))
  const line = personal.length && roll() < 0.75 ? pick(personal, roll) : pick(own.length && (!all.length || roll() < 0.5) ? own : all.length ? all : anyone, roll)
  said.push(line)
  if (said.length > 40) said.shift()
  return named(line, me, them)
}

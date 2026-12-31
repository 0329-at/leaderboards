import type { ArenaData, Corner, Fighter } from './types'

export interface Match {
  /** Out of 100, seen from the first fighter. 50 is even. */
  score: number
  winner: Corner | null
  knockout: boolean
  /** The first fighter's points in each round, out of 100. The other one gets the rest. */
  rounds: number[]
  /** Both life bars before the first round and after every round. */
  life: [number, number][]
}

/** What the first one gets out of 100 in one stat: in proportion, so half as much is 67 to 33. Loads are logarithms. */
export const points = (a: number | null, b: number | null) => (a === null || b === null ? 50 : 100 / (1 + Math.exp(a - b)))

/** The same formula as engine/score.py. A test compares them. */
export function judge(a: (number | null)[], b: (number | null)[], { draw, knockout }: Pick<ArenaData, 'draw' | 'knockout'>): Match {
  const split = a.map((load, i) => points(load, b[i]!))
  const score = split.reduce((sum, p) => sum + p, 0) / split.length
  const end: Omit<Match, 'life'> = {
    score,
    knockout: knockout !== null && Math.max(score, 100 - score) >= knockout,
    winner: Math.abs(score - 50) < draw ? null : score > 50 ? 0 : 1,
    rounds: split,
  }
  return { ...end, life: drain(end, knockout ?? 100) }
}

/**
 * Every round costs you the points your rival took. The scale makes a bar run empty exactly where a knockout begins,
 * so who is ahead on life is ahead on points. Short of a knockout a sliver is always left, and a draw ends level.
 */
function drain({ rounds, winner, knockout }: Omit<Match, 'life'>, full: number): [number, number][] {
  const cost = 100 / full / rounds.length
  const lost = [0, 0]
  const life: [number, number][] = [[100, 100]]
  rounds.forEach((p, i) => {
    lost[0]! += (100 - p) * cost
    lost[1]! += p * cost
    const left = lost.map((n) => Math.max(1, 100 - n)) as [number, number]
    if (i === rounds.length - 1) {
      if (winner === null) left.fill(Math.min(...left))
      else if (knockout) left[winner ? 0 : 1] = 0
    }
    life.push(left)
  })
  return life
}

export const match = (data: ArenaData, a: Fighter, b: Fighter): Match | null => (a.loads && b.loads ? judge(a.loads, b.loads, data) : null)

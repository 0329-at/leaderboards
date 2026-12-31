import { verdict } from './arena'
import type { ArenaData, Corner, Fighter, Verdict } from './types'

/** Win by this much and it is a knockout. */
export const KNOCKOUT = 70

export interface Match {
  /** Out of 100, seen from the first fighter. 50 is even. */
  score: number
  winner: Corner | null
  knockout: boolean
  /** Life lost each round, and by whom. */
  rounds: { loser: Corner | null; damage: number }[]
}

/** The same formula as engine/score.py. A test compares them. Six full wins empty a life bar, so the gap between two bars is the gap in score. */
export function judge(a: (number | null)[], b: (number | null)[], calls: Verdict[], draw: number): Match {
  const leads = calls.map((v, i) => (v === '=' ? 0 : Math.max(-1, Math.min(1, b[i]! - a[i]!))))
  const mean = leads.reduce((sum, p) => sum + p, 0) / leads.length
  const score = 50 + 50 * mean
  return {
    score,
    knockout: Math.max(score, 100 - score) >= KNOCKOUT,
    winner: Math.abs(mean) < draw ? null : mean > 0 ? 0 : 1,
    rounds: leads.map((p) => ({ loser: p ? ((p > 0 ? 1 : 0) as Corner) : null, damage: (Math.abs(p) * 100) / leads.length })),
  }
}

export function match(data: ArenaData, a: Fighter, b: Fighter): Match | null {
  return a.loads && b.loads ? judge(a.loads, b.loads, data.axes.map((_, i) => verdict(data, a, b, i)), data.draw) : null
}

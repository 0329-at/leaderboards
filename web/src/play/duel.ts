/**
 * The rules of the playable fight. No page, no pictures, no clock of its own: call step() sixty times a second.
 *
 * Everybody plays by the same rules and has the same strength. What a language measured has no say here,
 * and nothing that happens here is written down anywhere.
 *
 * Places are in steps towards each other. 0 is home, and `gap` is what is left between the two: at 0 they touch.
 */
import { pace, sample, seq, to } from '../motion/clip'
import type { Channel, Clip, Dice, Pose } from '../motion/clip'
import { BARE, DEFEATS, GUARD, POSES, VICTORIES, WORDS, perform } from '../motion/moves'
import type { Special } from '../lib/bout'
import type { Corner } from '../lib/types'

export const TICK = 1 / 60
export const ROUND_S = 60
/** Rounds it takes to win the match. */
export const NEED = 2
export const FULL = 100
const READY_S = 1.9
const OVER_S = 3.6
/** The world holds its breath while a special move is announced. */
export const POSE_S = 0.95
const WALK = 0.6
const RETREAT = 0.45
const JUMP_S = 0.64
const JUMP = 8
const LUNGE = 0.4
const WALL = -0.07
/** Close enough to be worried about a swing. */
const NEAR = 0.4
/** An early press still counts for this long. */
const PATIENCE = 0.2
/** Blocking at the very last moment turns the blow away. */
const PARRY_S = 0.13

export interface Keys { on: boolean; back: boolean; up: boolean; down: boolean; punch: boolean; kick: boolean; special: boolean }
export const IDLE: Keys = { on: false, back: false, up: false, down: false, punch: false, kick: false, special: false }
type Button = 'punch' | 'kick' | 'special'

interface Blow {
  clip: Clip
  reach: number
  hurt: number
  /** Seconds the other one can't do anything. */
  stun: number
  push: number
  /** Goes over somebody who crouches. */
  high?: boolean
  /** Only stopped by blocking low. */
  low?: boolean
  /** Knocks them off their feet. */
  fells?: boolean
  /** The next punch, if you keep pressing. */
  next?: BlowName
}
type BlowName = 'jab' | 'hook' | 'uppercut' | 'kick' | 'sweep' | 'dive'
const BLOWS: Record<BlowName, Blow> = {
  jab: { clip: pace(WORDS.jab!, 0.8), reach: 0.1, hurt: 5, stun: 0.3, push: 0.12, high: true, next: 'hook' },
  hook: { clip: pace(WORDS.hook!, 0.8), reach: 0.11, hurt: 8, stun: 0.34, push: 0.16, high: true, next: 'uppercut' },
  uppercut: { clip: WORDS.uppercut!, reach: 0.1, hurt: 13, stun: 0, push: 0.5, fells: true },
  kick: { clip: pace(WORDS.kick!, 0.95), reach: 0.15, hurt: 10, stun: 0.34, push: 0.4 },
  sweep: { clip: WORDS.sweepkick!, reach: 0.16, hurt: 9, stun: 0, push: 0.2, low: true, fells: true },
  dive: { clip: seq(to({ tf: -74, sf: -30, tb: 26, sb: 70, lean: -12, uf: 40, ub: -30 }, 90)), reach: 0.12, hurt: 11, stun: 0.42, push: 0.3 },
}
const SPECIAL_HURT = 32
/** What gets through a raised guard. */
const CHIP = 0.3

const CROUCH: Pose = { sy: -0.3, sx: 0.1, uf: 26, ub: -26, lean: 4 }
const AIR: Pose = { tf: -52, sf: 78, tb: -18, sb: 74, uf: -30, ub: 40 }

export type Doing = 'free' | 'blow' | 'special' | 'stun' | 'guard' | 'down' | 'end'
export interface Player {
  x: number
  y: number
  life: number
  meter: number
  wins: number
  doing: Doing
  /** Holding back, so ready to block. */
  guarding: boolean
  crouching: boolean
  /** What it does right now, and for how long already, in seconds. */
  clip: Clip | null
  loop: Clip | null
  t: number
  blow: BlowName | null
  /** Hits taken in a row without a chance to answer. */
  combo: number
}
interface Inner extends Player {
  vx: number
  vy: number
  air: boolean
  /** Which hits of this blow already counted. */
  spent: number
  hold: number
  safe: number
  braced: number
  walked: number
  keys: Keys
  wish: { button: Button; age: number } | null
  move: Special | null
  /** The pose it strikes while its special is announced. */
  boast: Clip | null
  shown: Pose
}

export type Happening =
  | { kind: 'fight' }
  | { kind: 'swing' | 'jump' | 'land'; who: Corner }
  | { kind: 'hit'; who: Corner; on: Corner; power: number; fells: boolean; combo: number; special: boolean }
  | { kind: 'block' | 'parry'; who: Corner; on: Corner }
  | { kind: 'special'; who: Corner; move: Special | null; clip: Clip }
  | { kind: 'over'; winner: Corner | null; ko: boolean; match: boolean }
  | { kind: 'round'; n: number }

export type Phase = 'ready' | 'fight' | 'over' | 'done'

/** When a special connects. One without a blow in it still counts, in the middle. */
export const specialLands = (c: Clip) => (c.lands.length ? c.lands : [c.ms / 2])
const other = (n: Corner): Corner => (n ? 0 : 1)
/** The same moves on the spot. Where a fighter stands is up to the rules. */
function still(c: Clip): Clip {
  const keys = { ...c.keys }
  delete keys.x
  return { ...c, keys }
}

export function createDuel(specials: [Special[], Special[]], roll: Dice = Math.random) {
  const one = <T>(list: T[]) => list[Math.floor(roll() * list.length)]!
  const fresh = (): Inner => ({
    x: 0, y: 0, vx: 0, vy: 0, air: false, life: FULL, meter: 0, wins: 0, doing: 'free', guarding: false, crouching: false, clip: null, loop: null, t: 0,
    blow: null, spent: 0, hold: 0, safe: 0, braced: 9, walked: 0, combo: 0, keys: IDLE, wish: null, move: null, boast: null, shown: {},
  })
  const both: [Inner, Inner] = [fresh(), fresh()]
  const decks: [Special[], Special[]] = [[], []]
  let phase: Phase = 'ready'
  let since = 0
  let clock = ROUND_S
  let freeze = 0
  let round = 1
  let news: Happening[] = []
  const gap = () => 1 - both[0].x - both[1].x

  /** The special that comes out next. Nobody repeats one before all of them had a turn. */
  function next(n: Corner): Special | null {
    if (!decks[n].length) decks[n] = specials[n].map((m) => [roll(), m] as const).toSorted((a, b) => a[0] - b[0]).map(([, m]) => m)
    return decks[n].at(-1) ?? null
  }
  function act(p: Inner, doing: Doing, clip: Clip | null, hold = clip ? clip.ms / 1000 : 0) {
    Object.assign(p, { doing, clip, loop: null, t: 0, hold, spent: 0, blow: null, move: null })
  }
  function swing(n: Corner, name: BlowName) {
    act(both[n], 'blow', still(BLOWS[name].clip))
    both[n].blow = name
    // Everybody leans in a little, so a blow that was nearly close enough is.
    if (!both[n].air) both[n].vx = LUNGE
    news.push({ kind: 'swing', who: n })
  }

  function special(n: Corner) {
    const p = both[n]
    const move = next(n)
    decks[n].pop()
    const clip = perform(move?.move.script ?? BARE.script, roll)
    act(p, 'special', clip)
    p.move = move
    p.boast = still(perform(one(POSES), roll))
    p.meter = 0
    freeze = POSE_S
    news.push({ kind: 'special', who: n, move, clip })
  }

  /** What the buttons ask for, if this fighter may do anything at all. */
  function obey(n: Corner) {
    const p = both[n]
    const { keys } = p
    p.crouching = p.doing === 'free' && !p.air && keys.down
    p.guarding = keys.back && !p.air && (p.doing === 'free' || p.doing === 'guard')
    if (p.doing === 'blow' && p.blow && p.wish && p.spent && !p.air) {
      // A blow that connected flows into the next one.
      const chain = p.wish.button === 'punch' ? BLOWS[p.blow].next : p.wish.button === 'kick' && (p.blow === 'jab' || p.blow === 'hook') ? 'kick' : null
      if (chain) { p.wish = null; return swing(n, chain) }
    }
    if (p.doing !== 'free') return
    if (p.air) {
      if (p.wish && p.wish.button !== 'special') { p.wish = null; swing(n, 'dive') }
      return
    }
    const wish = p.wish?.button
    // One show at a time.
    if (wish === 'special' && p.meter >= FULL && both[other(n)].doing !== 'special') { p.wish = null; return special(n) }
    if (wish === 'punch' || wish === 'kick') {
      p.wish = null
      return swing(n, wish === 'punch' ? (keys.down ? 'uppercut' : 'jab') : keys.down ? 'sweep' : 'kick')
    }
    if (keys.up) {
      p.air = true
      p.vy = (4 * JUMP) / JUMP_S
      p.vx = keys.on ? 1 : keys.back ? -0.75 : 0
      news.push({ kind: 'jump', who: n })
      return
    }
    const foe = both[other(n)]
    // Somebody is swinging: plant the feet and take it on the gloves.
    const brace = keys.back && gap() < NEAR && (foe.doing === 'blow' || foe.doing === 'special')
    p.vx = keys.down || brace ? 0 : keys.on ? WALK : keys.back ? -RETREAT : 0
  }

  function move(p: Inner) {
    p.t += TICK
    p.safe = Math.max(0, p.safe - TICK)
    if (p.doing === 'free' || p.air) p.x += p.vx * TICK
    else {
      p.x += p.vx * TICK
      p.vx *= 0.86
    }
    p.walked += p.doing === 'free' && !p.air ? p.vx * TICK : 0
    if (p.air) {
      p.y += p.vy * TICK
      p.vy -= ((8 * JUMP) / JUMP_S ** 2) * TICK
      if (p.y <= 0) {
        p.y = p.vy = p.vx = 0
        p.air = false
        news.push({ kind: 'land', who: both.indexOf(p) as Corner })
        if (p.doing === 'blow') act(p, 'free', null)
      }
    }
    if (p.doing !== 'free' && p.doing !== 'end' && p.t >= p.hold && !(p.blow === 'dive' && p.air)) {
      if (p.doing === 'down') p.safe = 0.35
      act(p, 'free', null)
      p.combo = 0
    }
  }

  /** Two bodies never share a spot, and nobody leaves the stage. Whoever has a wall behind them stays. */
  function part() {
    for (const p of both) p.x = Math.max(WALL, p.x)
    const over = -gap()
    if (over <= 0) return
    for (const p of both) p.x -= over / 2
    for (const [i, p] of both.entries()) {
      if (p.x >= WALL) continue
      both[i ? 0 : 1].x -= WALL - p.x
      p.x = WALL
    }
  }

  function strike(n: Corner, blow: Pick<Blow, 'hurt' | 'stun' | 'push' | 'low' | 'fells'>, big = false) {
    const [p, q] = [both[n], both[other(n)]]
    const on = other(n)
    if (q.guarding && (!blow.low || q.keys.down)) {
      if (q.braced < PARRY_S && !big) {
        q.meter = Math.min(FULL, q.meter + 20)
        act(q, 'guard', still(pace(WORDS.parry!, 0.6)))
        act(p, 'stun', still(WORDS.stagger!), 0.55)
        freeze = 0.1
        news.push({ kind: 'parry', who: n, on })
        return
      }
      act(q, 'guard', still(pace(WORDS.block!, 0.5)), 0.24)
      q.vx = -blow.push * 2.4
      q.life = Math.max(big ? 1 : 0, q.life - (big ? blow.hurt * CHIP : 0))
      q.meter = Math.min(FULL, q.meter + 5)
      p.meter = Math.min(FULL, p.meter + (big ? 0 : 3))
      freeze = 0.05
      news.push({ kind: 'block', who: n, on })
      return
    }
    const fells = !!blow.fells || q.air || q.life <= blow.hurt
    // The tenth hit in a row hurts less than the first.
    q.combo += 1
    q.life = Math.max(0, q.life - blow.hurt * Math.max(0.4, 1 - (q.combo - 1) * 0.12))
    q.meter = Math.min(FULL, q.meter + blow.hurt * 0.55)
    p.meter = Math.min(FULL, p.meter + (big ? 0 : blow.hurt * 0.85))
    const [combo] = [q.combo]
    if (fells) {
      act(q, 'down', still(WORDS[one(['launch', 'spinout'])]!), 0.95)
      q.vx = -blow.push * 2.6
    } else {
      const clip = still(WORDS[one(['reel', 'fold', 'stagger'])]!)
      act(q, 'stun', pace(clip, (blow.stun * 1000) / clip.ms))
      q.vx = -blow.push * 2.6
    }
    q.combo = combo
    q.air = false
    q.y = q.vy = 0
    freeze = big ? 0.12 : 0.05 + blow.hurt * 0.0045
    news.push({ kind: 'hit', who: n, on, power: Math.min(1, 0.2 + blow.hurt / 30), fells, combo, special: big })
  }

  function connect(n: Corner) {
    const [p, q] = [both[n], both[other(n)]]
    if (!p.clip) return
    const ms = p.t * 1000
    if (p.doing === 'blow' && p.blow && !p.spent) {
      const blow = BLOWS[p.blow]
      const from = p.clip.lands[0] ?? p.clip.ms
      if (ms < from || (p.blow !== 'dive' && ms > from + 60)) return
      const out = q.doing === 'down' || q.safe > 0 || q.y > 3.5 || (blow.high && q.crouching) || (p.blow === 'dive' && p.y > 6)
      if (out || gap() > blow.reach) return
      p.spent = 1
      strike(n, blow)
    }
    if (p.doing === 'special') {
      const lands = specialLands(p.clip)
      if (p.spent >= lands.length || ms < lands[p.spent]!) return
      const last = ++p.spent === lands.length
      // Jumping over it works. So does lying down.
      if (q.y > 3 || q.doing === 'down') return
      const wait = last ? 0 : (lands[p.spent]! - ms) / 1000 + 0.12
      const share = lands.length === 1 ? 1 : last ? 0.6 : 0.4 / (lands.length - 1)
      const before = q.combo
      strike(n, { hurt: SPECIAL_HURT * share, stun: Math.max(0.2, wait), push: last ? 0.7 : 0, fells: last }, true)
      if (!last) q.combo = before
    }
  }

  function finish(winner: Corner | null, ko: boolean) {
    if (winner !== null) both[winner].wins += 1
    const match = winner !== null && both[winner].wins >= NEED
    phase = 'over'
    since = 0
    for (const n of [0, 1] as Corner[]) {
      const p = both[n]
      p.guarding = p.crouching = false
      if (winner === null) act(p, 'end', null)
      else {
        const pose = n === winner ? one(Object.values(VICTORIES)) : one(Object.values(DEFEATS))
        // The winner takes a breath first.
        act(p, 'end', still(n === winner ? seq({ ms: 700, lands: [], keys: {} }, pose.start) : pose.start))
        p.loop = still(pose.loop)
        // Room to celebrate, and to lie down.
        if (n === winner) p.vx = -1.1
      }
    }
    news.push({ kind: 'over', winner, ko, match })
  }

  function reset() {
    for (const p of both) {
      const { meter, wins, keys } = p
      Object.assign(p, fresh(), { meter, wins, keys })
    }
    phase = 'ready'
    since = freeze = 0
    clock = ROUND_S
    news.push({ kind: 'round', n: round })
  }

  function step(keys: [Keys, Keys]): Happening[] {
    news = []
    for (const [i, p] of both.entries()) {
      const [was, now] = [p.keys, keys[i]!]
      if (p.wish && (p.wish.age += TICK) > PATIENCE) p.wish = null
      for (const button of ['punch', 'kick', 'special'] as const) if (now[button] && !was[button]) p.wish = { button, age: 0 }
      p.braced = now.back ? (was.back ? p.braced + TICK : 0) : 9
      p.keys = now
    }
    since += TICK
    if (phase === 'ready') {
      if (since < READY_S) return news
      phase = 'fight'
      for (const p of both) p.wish = null
      news.push({ kind: 'fight' })
    }
    if (freeze > 0) {
      freeze -= TICK
      return news
    }
    if (phase === 'fight') {
      clock = Math.max(0, clock - TICK)
      obey(0)
      obey(1)
    }
    both.forEach(move)
    if (phase === 'fight') {
      // Whoever swung first gets to hit first.
      for (const n of (both[0].t >= both[1].t ? [0, 1] : [1, 0]) as Corner[]) connect(n)
    }
    part()
    if (phase === 'fight') {
      const out = both.map((p) => p.life <= 0)
      if (out[0] || out[1]) finish(out[0] && out[1] ? null : out[0] ? 1 : 0, true)
      else if (clock <= 0) finish(both[0].life === both[1].life ? null : both[0].life > both[1].life ? 0 : 1, false)
    } else if (phase === 'over' && since > OVER_S) {
      if (both.some((p) => p.wins >= NEED)) phase = 'done'
      else { round += 1; reset() }
    }
    return news
  }

  /** How a fighter looks right now. `dt` is real time, so joints glide from one thing into the next. */
  function pose(n: Corner, dt: number): Pose {
    const p = both[n]
    let want: Pose = {}
    let [x, y, rot] = [p.x, p.y, 0]
    if (p.doing === 'special' && !p.t && p.boast) want = sample(p.boast, ((POSE_S - freeze) / POSE_S) * p.boast.ms)
    else if (p.clip) {
      const ms = p.t * 1000
      want = ms < p.clip.ms ? sample(p.clip, ms) : { ...sample(p.clip, p.clip.ms), ...(p.loop ? sample(p.loop, (ms - p.clip.ms) % p.loop.ms) : {}) }
      // A special move is written for two who stand at home. It crosses whatever is between them now.
      x += (want.x ?? 0) * (1 - p.x - both[other(n)].x)
      y += want.y ?? 0
      rot = want.rot ?? 0
    } else if (p.air) want = AIR
    else if (p.guarding && phase === 'fight') want = p.crouching ? { ...GUARD, sy: -0.3, sx: 0.08 } : GUARD
    else if (p.crouching) want = CROUCH
    else if (p.vx && phase === 'fight') {
      const swingOf = Math.sin(p.walked * 26)
      want = { tf: -30 * swingOf, tb: 30 * swingOf, uf: 14 * swingOf, ub: 14 * swingOf, lean: p.vx > 0 ? 6 : -4 }
    }
    const glide = 1 - Math.exp(-dt * 34)
    const joints = new Set([...Object.keys(p.shown), ...Object.keys(want)] as Channel[])
    const shown: Pose = {}
    for (const ch of joints) if (ch !== 'x' && ch !== 'y' && ch !== 'rot') shown[ch] = (p.shown[ch] ?? 0) + ((want[ch] ?? 0) - (p.shown[ch] ?? 0)) * glide
    p.shown = shown
    return { ...shown, x, y, rot }
  }

  return {
    step, pose, gap, next,
    players: both as readonly [Player, Player],
    /** Where a fighter is drawn, in steps from home. */
    get phase() { return phase },
    get clock() { return clock },
    get round() { return round },
  }
}
export type Duel = ReturnType<typeof createDuel>

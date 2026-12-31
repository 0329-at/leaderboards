import { onBeforeUnmount, watch } from 'vue'
import { other } from '../lib/arena'
import { balloon, meeting, quip } from '../lib/showtime'
import type { Corner, Mood } from '../lib/types'
import type { Arena } from './useArena'

/** Who says what, and when. Talk is for show: it is never part of the call or the play by play. */
export function useSpeech({ data, picks, lines, balloons, entrances, bout, play }: Arena) {
  const said: string[] = []
  let timers: number[] = []

  const later = (ms: number, act: () => void) => { timers.push(window.setTimeout(act, ms)) }
  function hush() {
    timers.forEach((t) => window.clearTimeout(t))
    timers = []
    lines[0] = lines[1] = ''
  }
  function say(who: Corner, mood: Mood, after = 0, hold = 2600, words?: string) {
    later(after, () => {
      const line = words ?? quip(data, picks[who], picks[other(who)], mood, said)
      balloons[who] = balloon(data, line, mood)
      lines[who] = line
      later(hold, () => { if (lines[who] === line) lines[who] = '' })
    })
  }

  watch(() => [...entrances] as const, (now, before) => {
    hush()
    const fresh = ([0, 1] as Corner[]).filter((n) => now[n] !== before[n])
    const old = meeting(data, picks, said)
    if (old) {
      say(old.first, 'enter', 900, 4600, old.lines[0])
      say(other(old.first), 'enter', 2700, 4200, old.lines[1])
    } else fresh.forEach((n, i) => say(n, 'enter', 900 + i * 1300, 3200))
  })
  watch(bout.status, (now) => {
    hush()
    if (now === 'running') {
      say(0, 'enter', 60, 1900)
      say(1, 'enter', 800, 1500)
    }
    if (now !== 'done' || !bout.outcome.value) return
    const { winner } = bout.outcome.value
    if (winner !== null) {
      say(winner, 'win', 1500, 6000)
      say(other(winner), 'lose', 2900, 6000)
    } else {
      const mood = bout.sparring.value ? 'nocontest' : 'draw'
      say(0, mood, 1300, 4500)
      say(1, mood, 2500, 4500)
    }
  })
  watch(bout.cut, (now) => { if (now) hush() })
  watch(bout.played, (n) => {
    const r = bout.round.value
    if (!r) return
    hush()
    const landed = bout.scene.value?.lands.at(-1)?.ms ?? 0
    if (r.attacker === null) say((n % 2) as Corner, 'close', landed + 200)
    else if (!r.scored) say(other(r.attacker), 'spar', landed + 250)
    // The one who got hit usually has something to say about it.
    else if (n % 3) say(other(r.attacker), 'hurt', landed + 250)
    else say(r.attacker, 'hit', landed + 450)
  })
  const deaf = play.on((h) => {
    if (h.kind === 'special') hush()
    if (h.kind === 'fight') hush()
    // Three in a row is worth a word. So is getting your best move swatted.
    if (h.kind === 'hit' && h.combo === 3 && !h.special) say(h.who, 'hit', 200, 1500)
    if (h.kind === 'parry') say(h.on, 'hit', 150, 1300)
    if (h.kind !== 'over') return
    hush()
    if (h.winner === null) return
    say(h.winner, 'win', 900, 2600)
    if (h.match) say(other(h.winner), 'lose', 2000, 1600)
  })
  watch(play.status, (now, was) => {
    if (now !== 'off' && was !== 'off') return
    hush()
    if (now !== 'off') say(other(play.me.value), 'taunt', 120, 1700)
  })
  onBeforeUnmount(() => {
    deaf()
    hush()
  })

  /** Pointing at a fighter gets a reaction, unless they are busy. */
  function poke(who: Corner) {
    if (bout.status.value === 'idle' && play.status.value === 'off' && !lines[who]) say(who, 'taunt')
  }
  return { lines, balloons, poke }
}

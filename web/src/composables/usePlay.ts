import { reactive, ref, shallowReactive, shallowRef, watch } from 'vue'
import type { useBout } from './useBout'
import { specials } from '../lib/bout'
import type { Special } from '../lib/bout'
import { other } from '../lib/arena'
import type { Corner, Fighter } from '../lib/types'
import { t } from '../lib/words'
import { tempo } from '../motion/puppet'
import { createDuel, FULL, IDLE, POSE_S, ROUND_S, TICK } from '../play/duel'
import type { Duel, Happening, Keys } from '../play/duel'
import { createRival, LEVELS } from '../play/rival'

/** What a hand can hold down. Left and right, because the person looks at a screen and not along a fighter. */
export type Button = 'left' | 'right' | 'up' | 'down' | 'punch' | 'kick' | 'special'
const BUTTONS: Button[] = ['left', 'right', 'up', 'down', 'punch', 'kick', 'special']
const none = () => Object.fromEntries(BUTTONS.map((b) => [b, false])) as Record<Button, boolean>
const WORD_MS = 1500
const TAG_MS = 1900

/** The arena as a game you play yourself. It starts from the two who are picked, and leaves no trace anywhere. */
export function usePlay(picks: [Fighter, Fighter], bout: ReturnType<typeof useBout>) {
  const status = ref<'off' | Duel['phase']>('off')
  const me = ref<Corner>(0)
  const level = ref(0)
  const round = ref(1)
  const clock = ref(ROUND_S)
  const life = reactive<[number, number]>([FULL, FULL])
  const meter = reactive<[number, number]>([0, 0])
  const wins = reactive<[number, number]>([0, 0])
  /** The move that comes out of a full meter. */
  const next = shallowReactive<(Special | null)[]>([null, null])
  /** The special being announced, and the name tag of the one that is running. */
  const cut = shallowRef<{ corner: Corner; move: Special | null; n: number } | null>(null)
  const tags = shallowReactive<({ move: Special; n: number } | null)[]>([null, null])
  const word = ref('')
  const listeners = new Set<(h: Happening) => void>()
  const held = none()
  /** Pressed since the last tick, however briefly. */
  const tapped = none()
  let duel: Duel | null = null
  let press = createRival(0)
  let frame = 0
  let last = 0
  let behind = 0
  let count = 0
  let timers: number[] = []
  const later = (ms: number, act: () => void) => { timers.push(window.setTimeout(act, ms)) }

  function hold(button: Button, down: boolean) {
    held[button] = down
    if (down) tapped[button] = true
  }
  function release() { Object.assign(held, none()) }

  /** Any pad that is plugged in plays too. */
  function pad(): Partial<Record<Button, boolean>> {
    const g = navigator.getGamepads?.().find((p) => p?.connected)
    if (!g) return {}
    const on = (...ids: number[]) => ids.some((i) => g.buttons[i]?.pressed)
    const [x = 0, y = 0] = g.axes
    return { left: x < -0.5 || on(14), right: x > 0.5 || on(15), up: y < -0.6 || on(12), down: y > 0.6 || on(13), punch: on(0, 2), kick: on(1), special: on(3, 5, 7) }
  }
  function mine(): Keys {
    const extra = pad()
    const is = (b: Button) => held[b] || tapped[b] || !!extra[b]
    const [on, back]: [Button, Button] = me.value ? ['left', 'right'] : ['right', 'left']
    return { on: is(on), back: is(back), up: is('up'), down: is('down'), punch: is('punch'), kick: is('kick'), special: is('special') }
  }

  function tell(h: Happening) {
    if (h.kind === 'round') word.value = t('round', { n: h.n })
    if (h.kind === 'fight') {
      word.value = t('splash.fight')
      later(700, () => { word.value = '' })
    }
    if (h.kind === 'over') {
      word.value = h.winner === null ? t('play.draw') : h.ko ? t('splash.ko') : t('play.time')
      later(WORD_MS, () => { word.value = '' })
    }
    if (h.kind === 'special') {
      const n = ++count
      word.value = ''
      cut.value = { corner: h.who, move: h.move, n }
      later(POSE_S * 1000, () => {
        if (cut.value?.n === n) cut.value = null
        if (h.move) tags[h.who] = { move: h.move, n }
      })
      later(POSE_S * 1000 + TAG_MS, () => { if (tags[h.who]?.n === n) tags[h.who] = null })
    }
  }

  function show() {
    if (!duel) return
    for (const n of [0, 1] as Corner[]) {
      const p = duel.players[n]
      life[n] = p.life
      meter[n] = p.meter
      wins[n] = p.wins
      next[n] = duel.next(n)
    }
    clock.value = Math.ceil(duel.clock)
    round.value = duel.round
    status.value = duel.phase
  }

  function tick(now: number) {
    frame = requestAnimationFrame(tick)
    if (!duel) return
    // After a hiccup the fight goes on from where it was, it doesn't catch up.
    behind += (Math.min(50, now - (last || now)) / 1000) * tempo.speed
    last = now
    while (behind >= TICK && duel) {
      behind -= TICK
      const [a, b] = [duel.players[me.value], duel.players[other(me.value)]]
      const you = mine()
      Object.assign(tapped, none())
      const it = duel.phase === 'fight' ? press(b, a, duel.gap()) : IDLE
      for (const h of duel.step(me.value ? [it, you] : [you, it])) {
        tell(h)
        listeners.forEach((hear) => hear(h))
      }
    }
    show()
  }

  function clean() {
    timers.forEach((id) => window.clearTimeout(id))
    timers = []
    cancelAnimationFrame(frame)
    duel = null
    word.value = ''
    cut.value = tags[0] = tags[1] = null
    last = behind = 0
    tempo.speed = 1
  }
  /** Take a corner. Without one it is the corner that just lost, because that is who needs you. */
  function start(at?: Corner) {
    const winner = bout.outcome.value?.winner ?? null
    me.value = at ?? (winner === null ? 0 : other(winner))
    bout.reset()
    clean()
    release()
    duel = createDuel([specials(picks[0]), specials(picks[1])])
    press = createRival(level.value)
    word.value = t('round', { n: 1 })
    show()
    frame = requestAnimationFrame(tick)
  }
  const again = () => start(me.value)
  function climb() {
    level.value = Math.min(LEVELS.length - 1, level.value + 1)
    again()
  }
  function quit() {
    if (status.value === 'off') return
    clean()
    status.value = 'off'
  }
  // The real fight always has the ring to itself.
  watch(bout.status, (now) => { if (now !== 'idle') quit() })

  return {
    status, me, level, round, clock, life, meter, wins, next, cut, tags, word,
    top: LEVELS.length - 1,
    start, again, climb, quit, hold, release,
    /** Hear about everything that happens. Gives back a way to stop. */
    on(hear: (h: Happening) => void) {
      listeners.add(hear)
      return () => { listeners.delete(hear) }
    },
    pose: (n: Corner) => (dt: number) => duel?.pose(n, dt) ?? {},
    at: (n: Corner) => duel?.players[n] ?? { x: 0, y: 0 },
  }
}

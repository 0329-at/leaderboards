import { onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { t } from '../lib/words'
import type { Ref } from 'vue'
import { defend, HOP, KNOCK, NO_WINNER, smack, SPECIAL, START, STEP, swing, TICK, WALK_ON, WHOOSH, WIN } from '../audio/effects'
import { createEngine } from '../audio/engine'
import { spells } from '../audio/spells'
import type { Sound } from '../audio/spells'
import { babble } from '../audio/voice'
import { direct } from '../motion/show'
import type { Cue } from '../motion/show'
import type { Engine } from '../audio/engine'
import { BARE } from '../motion/moves'
import { POSE_S, specialLands } from '../play/duel'
import { keep, recall } from '../lib/storage'
import type { Fighter } from '../lib/types'
import type { Arena } from './useArena'

const TOUCHABLE = 'button,a,label,select'

/** Off until somebody asks for it. Nothing is loaded or created before that. */
export function useSound(arena: Arena, stage: Ref<number>) {
  const { bout, play: game, picks, entrances, announce } = arena
  const able = 'AudioContext' in window
  const on = ref(false)
  let engine: Engine | null = null

  /** The sounds these two could need. Making them takes a moment, so it happens before the bell. */
  const needs = (f: Fighter) => Object.values(f.moves).flatMap(({ fx }) => direct(fx, arena.data.effects.combos, [], 0)).map(({ name }): [Sound, number] => [`fx-${name}`, 0])
  const moves = () => picks.flatMap(needs)

  function start() {
    engine ??= createEngine()
    void engine.wake()
    void engine.warm(moves())
    void play()
  }

  async function play() {
    const name = await engine?.song(stage.value)
    if (!on.value || typeof name !== 'string') return
    if (name) announce(t('sound.playing'), name)
    else announce(t('sound.failed'), t('sound.failed.text'))
  }

  function toggle() {
    on.value = !on.value
    keep('sound', on.value ? 'on' : null)
    if (on.value) start()
    else {
      engine?.fight(false)
      void engine?.sleep()
    }
  }

  // Browsers stay silent until the first click, so a remembered "on" waits for one.
  const waiting = new AbortController()
  function first(e: Event) {
    waiting.abort()
    if (on.value && !(e.target instanceof Element && e.target.closest('.sound'))) start()
  }

  const live = () => (on.value ? engine : null)
  const hidden = () => { if (on.value && engine) void (document.hidden ? engine.sleep() : engine.wake()) }

  let under: Element | null = null
  function hover(e: PointerEvent) {
    const next = e.target instanceof Element ? e.target.closest(TOUCHABLE) : null
    if (next && next !== under && e.pointerType === 'mouse') live()?.play(TICK)
    under = next
  }
  const click = (e: Event) => { if (e.target instanceof Element && e.target.closest(TOUCHABLE)) live()?.play(KNOCK) }

  onMounted(() => {
    on.value = able && recall('sound') === 'on'
    if (on.value) for (const kind of ['pointerdown', 'keydown']) document.addEventListener(kind, first, { signal: waiting.signal, capture: true })
    document.addEventListener('visibilitychange', hidden)
  })
  onBeforeUnmount(() => {
    deaf()
    waiting.abort()
    document.removeEventListener('visibilitychange', hidden)
    void engine?.ctx.close()
  })

  watch(() => picks.map((f) => f.lang).join(), () => void live()?.warm(moves()))
  watch(stage, () => { if (live()) void play() })

  watch(() => [...entrances] as const, (now, before) => {
    const e = live()
    if (!e) return
    e.play(WALK_ON)
    e.introduce(picks[now[1] > before[1] && now[0] === before[0] ? 1 : 0].lang, 0.2)
  })

  watch(bout.status, (now) => {
    const e = live()
    if (!e) return
    e.fight(now === 'running')
    if (now !== 'done' || !bout.outcome.value) return
    const { winner } = bout.outcome.value
    e.play(winner === null ? NO_WINNER : WIN)
    e.duck(winner === null ? 0.6 : 0.25, winner === null ? 0.5 : 0.9)
    if (winner !== null) e.introduce(picks[winner].lang, 0.75, true)
  })

  watch(bout.played, () => {
    const e = live()
    const r = bout.round.value
    if (!e || !r) return
    const lands = bout.scene.value?.lands ?? []
    if (r.attacker === null) return e.play(defend(lands.map(({ ms, on, defense = 'block' }) => ({ at: ms / 1000, side: on ? 1 : -1, defense }))))
    const times = lands.map(({ ms }) => ms / 1000)
    const side = r.attacker ? 1 : -1
    e.play([...swing(side, r.scored, r.big, times), ...spells(bout.cues.value, side)])
    if (r.scored) e.duck(0.4, 0.14, Math.max(0, (times.at(-1) ?? 0.33) - 0.01))
  })
  for (const n of [0, 1] as const) watch(() => arena.lines[n], (line) => live()?.speak(n, line ? babble(line, picks[n].lang, arena.balloons[n] ?? null) : []))
  // The bell belongs to the word on the screen.
  watch(bout.splash, (word) => { if (word === t('splash.fight') || word === t('splash.spar')) live()?.play(START) })
  watch(bout.cut, (now) => { if (now) live()?.play(SPECIAL) })

  const deaf = game.on((h) => {
    const e = live()
    if (!e) return
    const side = 'who' in h && h.who ? 1 : -1
    if (h.kind === 'fight') { e.play(START); e.fight(true) }
    if (h.kind === 'swing') e.play(WHOOSH(side))
    if (h.kind === 'jump') e.play(HOP(side))
    if (h.kind === 'land') e.play(STEP(side))
    if (h.kind === 'hit') e.play(smack(side, h.power, h.fells))
    if (h.kind === 'block' || h.kind === 'parry') e.play(defend([{ at: 0, side: -side, defense: h.kind }]))
    if (h.kind === 'special') {
      const cues = direct((h.move?.move ?? BARE).fx, arena.data.effects.combos, specialLands(h.clip), h.clip.ms)
      e.play([...SPECIAL, ...spells(cues, side).map((s) => ({ ...s, at: (s.at ?? 0) + POSE_S }))])
    }
    if (h.kind !== 'over') return
    e.play(h.match ? WIN : NO_WINNER)
    e.duck(h.match ? 0.25 : 0.6, h.match ? 0.9 : 0.4)
    if (h.match && h.winner !== null) e.introduce(picks[h.winner].lang, 0.75, true)
  })
  watch(game.status, (now) => { if (now === 'off' || now === 'done') live()?.fight(false) })

  /** Somebody meets a fighter outside the ring, and makes it show a move. */
  const meet = (f: Fighter) => void live()?.warm(needs(f))
  function demo(f: Fighter, lands: number[], cues: Cue[]) {
    const e = live()
    if (!e) return
    const times = lands.map((ms) => ms / 1000)
    void e.warm(needs(f)).then(() => {
      e.play([...swing(1, true, true, times), ...spells(cues, 1)])
      e.duck(0.4, 0.14, Math.max(0, (times.at(-1) ?? 0.33) - 0.01))
    })
  }

  return { able, on, toggle, hover, click, meet, demo }
}

<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, useId } from 'vue'
import { useArena } from '../composables/useArena'
import { useTween } from '../composables/useTween'
import { beltsOf, grade, headline, reach } from '../lib/arena'
import { calm } from '../lib/storage'
import type { Fighter } from '../lib/types'
import { t } from '../lib/words'

/**
 * One fighter on a round dial, like the stat cards in JoJo's Bizarre Adventure. The dial fades in while its ring
 * turns, all six points leave the middle together, and then the letters come up clockwise. Press it to see that again.
 */
const props = defineProps<{ fighter: Fighter }>()
const { data, hotAxis } = useArena()
const id = useId()
const [DISC, LETTER, NAME, RING, EDGE] = [122, 149, 175, 196, 210]
/** When the letters start, how far apart they are, and how they flicker, in milliseconds. */
const [LETTERS, APART, FLICKER] = [1950, 110, 60]
const SCALE = ['A', 'B', 'C', 'D', 'E']
const at = (axis: number, r: number) => { const a = (Math.PI * (60 * axis - 90)) / 180; return [r * Math.cos(a), r * Math.sin(a)] as const }
const list = (points: (readonly [number, number])[]) => points.map((p) => p.map((v) => v.toFixed(1)).join(' ')).join(' ')
const SPOKES = data.axes.map((_, i) => `M0 0L${list([at(i, DISC)])}`).join('')
const TICKS = data.axes.flatMap((_, i) => [0.2, 0.4, 0.6, 0.8].map((r) => {
  const [[x, y], [u, v]] = [at(i, DISC * r), at(i + 1.5, 3.5)]
  return `M${list([[x - u, y - v]])}L${list([[x + u, y + v]])}`
})).join('')
/** Names bend along the ring. The lower ones run the other way, so nobody has to read upside down. */
const arcs = data.axes.map((_, i) => {
  const under = i > 1 && i < 5
  const r = under ? NAME + 12 : NAME
  const [from, to] = [at(i - 0.5, r), at(i + 0.5, r)]
  return under ? `M${list([to])}A${r} ${r} 0 0 0 ${list([from])}` : `M${list([from])}A${r} ${r} 0 0 1 ${list([to])}`
})
const names = computed(() => data.axes.map((a) => { const name = t(`axis.${a.id}`); return { name, size: Math.min(17, 235 / name.length) } }))
const now = useTween(() => data.axes.map((_, i) => reach(data, props.fighter.loads?.[i], i)), 620)
const shape = computed(() => list(now.value.map((r, i) => at(i, DISC * r))))
const belts = computed(() => new Set(beltsOf(data, props.fighter).map((b) => b.i)))
const grades = computed(() => data.axes.map((_, i) => (typeof props.fighter.loads?.[i] === 'number' ? grade(reach(data, props.fighter.loads[i], i)) : '–')))

const take = ref(0)
const since = ref(Infinity)
const letters = computed(() => grades.value.map((mine, i) => {
  const step = Math.floor((since.value - LETTERS - i * APART) / FLICKER)
  return mine !== '–' && step >= 0 && step < 4 ? SCALE[(SCALE.indexOf(mine) + 4 - step) % 5]! : mine
}))
let clock: ReturnType<typeof setInterval> | undefined
function play() {
  clearInterval(clock)
  if (calm()) return
  take.value++
  const began = performance.now()
  since.value = 0
  clock = setInterval(() => {
    since.value = performance.now() - began
    if (since.value > LETTERS + 6 * APART + 4 * FLICKER) clearInterval(clock)
  }, FLICKER / 2)
}
onMounted(play)
onBeforeUnmount(() => clearInterval(clock))
</script>

<template>
  <svg :key="take" class="dial" viewBox="-214 -214 428 428" role="img" :aria-label="t('radar.alt', { names: fighter.name })" :style="{ '--c': fighter.color }" @click="play()">
    <defs><path v-for="(d, i) in arcs" :id="`${id}n${i}`" :key="i" :d="d" /></defs>
    <circle class="back" :r="EDGE" />
    <g class="ring"><circle :r="EDGE" /><circle :r="RING" /><circle class="studs" :r="(EDGE + RING) / 2" pathLength="24" :stroke-width="EDGE - RING" /></g>
    <circle class="disc" :r="DISC" />
    <polygon class="shape-of" :points="shape" />
    <path class="ink" :d="SPOKES + TICKS" />
    <circle class="ink" :r="DISC" />
    <text v-for="(s, i) in SCALE" :key="s" class="scale" x="6" :y="-DISC * (.9 - i * .2) + 4.500">{{ s }}</text>
    <g
      v-for="(n, i) in names" :key="i" class="stat" :class="{ hot: hotAxis === i, belt: belts.has(i), blank: grades[i] === '–' }"
      @pointerenter="hotAxis = i" @pointerleave="hotAxis = null"
    >
      <title>{{ n.name }}: {{ headline(data, fighter, i) }}. {{ grades[i] === '–' ? '' : t('radar.grade', { axis: n.name }) }}</title>
      <text class="name" :style="{ fontSize: `${n.size}px` }"><textPath :href="`#${id}n${i}`" startOffset="50%">{{ n.name }}</textPath></text>
      <text class="grade" :x="at(i, LETTER)[0]" :y="at(i, LETTER)[1] + 11" :style="{ animationDelay: `${LETTERS + i * APART}ms` }">{{ letters[i] }}</text>
    </g>
  </svg>
</template>

<style>
.dial {
  --line: #f4ecd9;
  display: block;
  width: 100%;
  height: 100%;
  min-height: 0;
  cursor: pointer;
  user-select: none;
}

.dial .back {
  fill: rgb(10 8 16/.3);
}

.dial .disc {
  fill: rgb(10 8 16/.42);
}

.dial .ring circle,
.dial .ink {
  fill: none;
  stroke: var(--line);
  stroke-width: 1.8;
}

.dial .ink {
  stroke-opacity: .85;
}

.dial .ring .studs {
  stroke-width: 14;
  stroke-dasharray: .16 .84;
}

/* Flat, with no edge and no glow, as if printed. */
.dial .shape-of {
  fill: color-mix(in srgb, var(--c) 82%, #fff);
  fill-opacity: .82;
}

.dial text {
  fill: var(--line);
  text-anchor: middle;
}

.dial .scale {
  font: 700 12px/1 var(--body);
  text-anchor: start;
}

.dial .name {
  font-family: var(--shout);
  font-weight: 800;
  letter-spacing: .03em;
  text-transform: uppercase;
}

.dial .grade {
  font: 900 31px/1 var(--shout);
}

.dial .belt text {
  fill: #ffd977;
}

.dial .hot text {
  fill: #fff;
}

.dial .blank {
  opacity: .45;
}

@media (prefers-reduced-motion:no-preference) {
  .dial {
    animation: dial-in .55s ease-out backwards;
  }

  .dial .ring {
    animation: dial-ring 2.5s cubic-bezier(.2, .5, .3, 1);
  }

  .dial .shape-of {
    animation: dial-open 1.3s cubic-bezier(.4, .3, .6, 1) .6s backwards;
  }

  .dial .grade {
    animation: dial-letter .2s linear backwards;
  }

  .dial .stat text {
    transition: fill .15s;
  }

  @keyframes dial-in {
    from { opacity: 0; transform: scale(.78); }
  }

  @keyframes dial-ring {
    from { transform: rotate(-150deg); }
  }

  @keyframes dial-open {
    from { transform: scale(0); }
  }

  @keyframes dial-letter {
    from { opacity: 0; }
  }
}
</style>

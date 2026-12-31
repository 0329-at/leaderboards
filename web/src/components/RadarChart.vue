<script setup lang="ts">
import { computed, useId } from 'vue'
import { useArena } from '../composables/useArena'
import { useTween } from '../composables/useTween'
import { find, reach, verdict } from '../lib/arena'
import { t } from '../lib/words'
import { GLYPHS, RADIUS, outline, point, territory } from '../lib/radar'
import type { Fighter } from '../lib/types'

/** One or two fighters over the six stats. Wider is better, and each wedge glows for whoever leads it. */
const props = defineProps<{ fighters: readonly Fighter[]; now?: number | null }>()
const { data, hotAxis } = useArena()
const id = useId()
const RINGS = [0.25, 0.5, 0.75]
const FULL = outline(data.axes.map(() => 1))
const BADGE = 'M0-17 14.700-8.500V8.500L0 17-14.700 8.500V-8.500Z'
const spots = data.axes.map(({ id: axis }, i) => {
  const [x, y] = point(i, 1.17)
  const side = i % 3 === 0 ? 0 : i < 3 ? 1 : -1
  return { axis, glyph: GLYPHS[axis], x, y, tx: side * 25, ty: side ? 6 : i ? 36 : -25, anchor: side === 0 ? 'middle' : side > 0 ? 'start' : 'end' }
})
/** A long label at the side breaks before its last word, so it stays inside the picture. */
const lines = (label: string, side: boolean) => side && label.length > 13 ? label.split(/ (?=\S+$)/) : [label]
const goal = () => props.fighters.flatMap((f) => data.axes.map((_, i) => reach(data, f.loads?.[i], i)))
const now = useTween(goal, 620, true)
const shapes = computed(() => props.fighters.map((_, n) => now.value.slice(n * 6, n * 6 + 6)))
const back = computed(() => props.fighters.map((_, i) => props.fighters.length - 1 - i))
const leads = computed(() => data.axes.map((_, i) => {
  const [a, b] = props.fighters
  if (!a || !b) return a && find(data, data.holders[i] ?? '')?.id === a.id ? 'p1' : ''
  return { a: 'p1', b: 'p2', '=': '' }[verdict(data, a, b, i)]
}))
const isHot = (i: number) => props.now === i || hotAxis.value === i
const summary = computed(() => t('radar.alt', { names: props.fighters.map((f) => f.name).join(', ') }))
</script>

<template>
  <svg class="radar" viewBox="-310 -240 620 480" role="img" :aria-label="summary">
    <defs>
      <radialGradient :id="`${id}core`" gradientUnits="userSpaceOnUse" cx="0" cy="0" :r="RADIUS">
        <stop offset="0" stop-color="#7a66bd" stop-opacity=".85" /><stop offset=".55" stop-color="#2c2350" stop-opacity=".85" /><stop offset="1" stop-color="#130e20" stop-opacity=".9" />
      </radialGradient>
      <radialGradient v-for="n in back" :id="`${id}fill${n}`" :key="n" :class="`p${n + 1}`" gradientUnits="userSpaceOnUse" cx="0" cy="0" :r="RADIUS">
        <stop class="tint" offset=".1" stop-opacity=".04" /><stop class="tint" offset="1" stop-opacity=".5" />
      </radialGradient>
      <linearGradient :id="`${id}beam`" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="0" :y2="-RADIUS">
        <stop offset="0" stop-color="#fff" stop-opacity="0" /><stop offset="1" stop-color="#fff" stop-opacity=".9" />
      </linearGradient>
      <linearGradient :id="`${id}scan`" gradientUnits="userSpaceOnUse" x1="-95" y1="-95" x2="0" y2="-120">
        <stop offset="0" stop-color="#cbbcff" stop-opacity="0" /><stop offset="1" stop-color="#cbbcff" stop-opacity=".3" />
      </linearGradient>
      <clipPath :id="`${id}hex`"><polygon :points="FULL" /></clipPath>
    </defs>

    <g class="radar-bezel"><circle r="172" /><circle class="ticks" r="172" pathLength="360" /></g>
    <polygon class="radar-core" :points="FULL" :fill="`url(#${id}core)`" />
    <polygon v-for="(_, i) in spots" :key="`t${i}`" class="radar-wedge" :class="[leads[i], { now: isHot(i) }]" :points="territory(i)" />
    <g :clip-path="`url(#${id}hex)`"><path class="radar-scan" d="M0 0-160-160A226 226 0 0 1 0-226Z" :fill="`url(#${id}scan)`" /></g>
    <g class="web">
      <polygon v-for="r in RINGS" :key="r" :points="outline(data.axes.map(() => r))" />
      <line v-for="(_, i) in spots" :key="i" :x2="point(i, 1)[0]" :y2="point(i, 1)[1]" />
      <polygon class="rim" :points="FULL" />
    </g>
    <path v-for="(_, i) in spots" v-show="isHot(i)" :key="`b${i}`" class="radar-beam" :d="`M-13 ${-RADIUS}H13L0 0Z`" :transform="`rotate(${60 * i})`" :fill="`url(#${id}beam)`" />

    <polygon v-for="n in back" :key="`f${n}`" class="radar-fill" :points="outline(shapes[n]!)" :fill="`url(#${id}fill${n})`" />
    <g v-for="n in back" :key="n" class="radar-blade" :class="`p${n + 1}`">
      <polygon class="radar-halo" :points="outline(shapes[n]!)" />
      <polygon class="area" :points="outline(shapes[n]!)" />
      <polygon class="radar-spark" :points="outline(shapes[n]!)" pathLength="1000" />
      <template v-if="fighters[n]!.loads">
        <g v-for="(r, i) in shapes[n]" :key="i" :transform="`translate(${point(i, r).join(' ')})`">
          <circle v-if="props.now === i" class="radar-wave" r="10" />
          <g class="radar-gem" :class="{ now: isHot(i) }"><path v-if="n === 0" d="M0-8 8 0 0 8-8 0Z" /><circle v-else r="6" /></g>
        </g>
      </template>
    </g>

    <g
      v-for="(s, i) in spots" :key="`s${i}`" class="radar-spot" :class="[leads[i], { now: isHot(i) }]" :transform="`translate(${s.x} ${s.y})`"
      @pointerenter="hotAxis = i" @pointerleave="hotAxis = null"
    >
      <g class="radar-badge">
        <path class="radar-plate" :d="BADGE" />
        <path v-if="s.glyph" class="radar-glyph" transform="translate(-9 -9) scale(.75)" :d="s.glyph" />
        <circle v-else class="radar-dot" r="4" />
      </g>
      <text :x="s.tx" :y="s.ty" :text-anchor="s.anchor" :class="{ now: props.now === i, hot: hotAxis === i }"><tspan v-for="(line, l) in lines(t(`axis.${s.axis}`), s.anchor !== 'middle')" :key="l" :x="s.tx" :dy="l ? '1.1em' : 0">{{ line }}</tspan></text>
    </g>
  </svg>
</template>

<style>
.radar {
  --none: #8d86a3;
  display: block;
  width: 100%;
  height: 100%;
  min-height: 0;
}

.radar .p1 {
  --ink-of: var(--one);
}

.radar .p2 {
  --ink-of: var(--two);
}

.radar .tint {
  stop-color: var(--ink-of);
}

.radar-bezel circle {
  fill: none;
  stroke: #6d5fa3;
  stroke-opacity: .35;
}

.radar-bezel .ticks {
  stroke-opacity: .8;
  stroke-width: 7;
  stroke-dasharray: 1 5;
}

.radar-wedge {
  fill: var(--ink-of, transparent);
  fill-opacity: .1;
}

.radar-wedge.now {
  fill: var(--ink-of, var(--none));
  fill-opacity: .34;
}

.web * {
  fill: none;
  stroke: #a99bd8;
  stroke-opacity: .28;
}

.web .rim {
  stroke: #cfc4f5;
  stroke-opacity: .75;
  stroke-width: 2.5;
}

.radar-beam {
  opacity: .55;
}

.radar-blade .radar-halo {
  fill: none;
  stroke: var(--ink-of);
  stroke-width: 15;
  stroke-opacity: .2;
  stroke-linejoin: round;
}

.radar-blade .area {
  fill: none;
  stroke: color-mix(in srgb, var(--ink-of) 78%, #fff);
  stroke-width: 3.5;
  stroke-linejoin: round;
}

.radar-blade .radar-spark {
  fill: none;
  stroke: #fff;
  stroke-width: 3.5;
  stroke-linecap: round;
  stroke-dasharray: 46 454;
  stroke-opacity: .85;
}

.radar-gem > * {
  fill: #fff;
  stroke: var(--ink-of);
  stroke-width: 3.5;
}

.radar-gem.now {
  transform: scale(1.7);
}

.radar-wave {
  fill: none;
  stroke: var(--ink-of);
  stroke-width: 4;
  opacity: 0;
}

.radar-spot {
  cursor: default;
}

.radar-plate {
  fill: #1c1630;
  stroke: var(--ink-of, var(--none));
  stroke-width: 2.5;
}

.radar-glyph {
  fill: none;
  stroke: #f3effc;
  stroke-width: 2.2;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.radar-spot .radar-dot {
  fill: #f3effc;
}

.radar-spot.now .radar-plate {
  fill: var(--ink-of, var(--none));
}

.radar-spot.now .radar-glyph {
  stroke: #120e1d;
}

.radar-spot.now .radar-badge {
  transform: scale(1.3);
}

.radar text {
  fill: #e4dff0;
  font: 700 18px var(--display, var(--body));
  letter-spacing: .02em;
  paint-order: stroke;
  stroke: #120d1f;
  stroke-width: 5;
  stroke-linejoin: round;
}

.radar text.now,
.radar text.hot {
  fill: #fff;
}

@media (max-width:54rem) {
  .stage .radar {
    grid-column: 1/-1;
    max-height: 15rem;
  }
}

@media (prefers-reduced-motion:no-preference) {
  .radar-bezel .ticks {
    animation: radar-turn 60s linear infinite reverse;
  }

  .radar-scan {
    animation: radar-turn 7s linear infinite;
  }

  .radar-blade .radar-spark {
    animation: radar-run 4.5s linear infinite;
  }

  .radar-blade.p2 .radar-spark {
    animation-duration: 5.6s;
    animation-direction: reverse;
  }

  .radar-wave {
    animation: radar-hit .9s cubic-bezier(.1, .7, .3, 1) 2;
  }

  .radar-gem,
  .radar-badge {
    transition: transform .3s cubic-bezier(.3, 2, .5, 1);
  }

  .radar-wedge,
  .radar-plate,
  .radar text {
    transition: fill .25s, fill-opacity .25s, stroke .25s;
  }
}

@keyframes radar-turn {
  to {
    transform: rotate(360deg);
  }
}

@keyframes radar-run {
  to {
    stroke-dashoffset: -1000;
  }
}

@keyframes radar-hit {
  from {
    opacity: 1;
    transform: scale(.4);
  }

  to {
    opacity: 0;
    transform: scale(4.5);
  }
}
</style>

<script setup lang="ts">
import { computed, ref, useId } from 'vue'
import { useArena } from '../composables/useArena'
import { headline } from '../lib/arena'
import { spread } from '../lib/spread'
import type { AxisId } from '../lib/types'
import { t } from '../lib/words'
import LogoMark from './LogoMark.vue'

/** Speed against one other stat. Everybody on the edge is unbeaten at both, and in the shade somebody beats you twice. */
const props = defineProps<{ axis: AxisId }>()
const { data } = useArena()
const id = useId()
const [WIDE, HIGH, PAD] = [320, 206, 22]
const at = (axis: AxisId) => data.axes.findIndex((a) => a.id === axis)
const [x, y] = [at('peak'), at(props.axis)]
const hot = ref<string | null>(null)
const all = data.fighters.filter((f) => typeof f.loads?.[x] === 'number' && typeof f.loads[y] === 'number')
/** Smaller marks when there are many. */
const SIZE = Math.max(11, Math.min(25, 100 / Math.sqrt(all.length || 1)))
const dots = computed(() => {
  const place = (i: number, load: number, room: number) => {
    const loads = all.map((f) => f.loads![i]!)
    const [low, high] = [Math.min(...loads), Math.max(...loads)]
    return PAD + (high === low ? 0.5 : (high - load) / (high - low)) * (room - 2 * PAD)
  }
  const points = all.map((f) => ({ x: place(x, f.loads![x]!, WIDE), y: HIGH - place(y, f.loads![y]!, HIGH) }))
  const marks = spread(points, SIZE + 6, WIDE, HIGH)
  return all.map((f, i) => ({
    f, ...points[i]!, mark: marks[i]!, away: Math.hypot(points[i]!.x - marks[i]!.x, points[i]!.y - marks[i]!.y) > SIZE * 0.3,
    edge: !all.some((g) => g !== f && g.loads![x]! <= f.loads![x]! && g.loads![y]! <= f.loads![y]!),
  }))
})
const edge = computed(() => {
  const steps = dots.value.filter((d) => d.edge).toSorted((a, b) => a.x - b.x)
  return steps.length ? `M0 ${steps[0]!.y.toFixed(1)}${steps.map((d) => `V${d.y.toFixed(1)}H${d.x.toFixed(1)}`).join('')}V${HIGH}` : ''
})
const picked = computed(() => dots.value.find((d) => d.f.id === hot.value))
</script>

<template>
  <figure class="map" :class="{ busy: picked }">
    <figcaption><b>{{ t(`axis.${axis}`) }}</b><span v-if="picked"><em :style="{ '--c': picked.f.color }">{{ picked.f.name }}</em> {{ headline(data, picked.f, y) }}</span></figcaption>
    <svg class="plot" :viewBox="`0 0 ${WIDE} ${HIGH}`" role="img" :aria-label="t('rank.maps.alt', { axis: t(`axis.${axis}`) })">
      <defs>
        <linearGradient :id="`${id}shade`" x1="1" y1="0" x2="0" y2="1"><stop offset="0" stop-color="var(--glow)" stop-opacity=".34" /><stop offset=".75" stop-color="var(--glow)" stop-opacity=".03" /></linearGradient>
        <linearGradient :id="`${id}line`" gradientUnits="userSpaceOnUse" x1="0" y1="0" :x2="WIDE" :y2="HIGH"><stop offset="0" stop-color="#e6dcff" /><stop offset="1" stop-color="var(--glow)" /></linearGradient>
      </defs>
      <path class="grid" :d="[1, 2, 3].map((n) => `M${WIDE * n / 4} 0V${HIGH}M0 ${HIGH * n / 4}H${WIDE}`).join('')" />
      <path class="shade" :d="`${edge}H0Z`" :fill="`url(#${id}shade)`" />
      <path class="edge halo" :d="edge" pathLength="1" />
      <path class="edge" :d="edge" pathLength="1" :stroke="`url(#${id}line)`" />
      <path class="axes" :d="`M0 0V${HIGH}H${WIDE}`" />
      <path v-if="picked" class="cross" :d="`M0 ${picked.y}H${picked.x}V${HIGH}`" :style="{ '--c': picked.f.color }" />
      <g v-for="d in dots" :key="`p${d.f.id}`" class="true" :class="{ hot: hot === d.f.id }" :style="{ '--c': d.f.color }">
        <template v-if="d.away"><line :x1="d.x" :y1="d.y" :x2="d.mark.x" :y2="d.mark.y" /><circle :cx="d.x" :cy="d.y" r="2.6" /></template>
      </g>
      <a
        v-for="(d, i) in dots" :key="d.f.id" :href="`#/fighter/${d.f.lang}`" :class="{ edged: d.edge, hot: hot === d.f.id }" :style="{ '--i': i, '--c': d.f.color }"
        :aria-label="`${d.f.name}: ${headline(data, d.f, y)}, ${headline(data, d.f, x)}`" :transform="`translate(${d.mark.x.toFixed(1)} ${d.mark.y.toFixed(1)})`"
        @pointerenter="hot = d.f.id" @pointerleave="hot = null" @focus="hot = d.f.id" @blur="hot = null"
      >
        <g class="chip">
          <rect :x="-SIZE / 2 - 1" :y="-SIZE / 2 - 1" :width="SIZE + 2" :height="SIZE + 2" :rx="SIZE * .27" />
          <g :transform="`translate(${-SIZE / 2} ${-SIZE / 2}) scale(${SIZE / 48})`"><LogoMark :fighter="d.f" :data-face="null" width="48" height="48" /></g>
        </g>
      </a>
    </svg>
    <p><span v-if="picked">{{ headline(data, picked.f, x) }}</span><b>{{ t('axis.peak') }}</b></p>
  </figure>
</template>

<style>
.maps {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(16rem, 1fr));
  gap: .8rem;
}

.map {
  margin: 0;
  padding: .8rem 1rem .7rem;
  border: 1px solid var(--border);
  border-radius: .6rem;
  background: linear-gradient(180deg, rgb(255 255 255/.035), transparent 40%), var(--card);
}

.map figcaption,
.map p {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: .6rem;
  height: 1.5rem;
  margin: 0;
  overflow: hidden;
  white-space: nowrap;
  font: 600 .8rem/1.5rem var(--body);
  color: #cfc8de;
}

.map figcaption {
  margin-bottom: .5rem;
}

.map p {
  margin-top: .35rem;
}

.map figcaption b,
.map p b {
  font: 800 .92rem/1.5rem var(--shout);
  text-transform: uppercase;
  color: var(--ink);
}

.map p b {
  margin-left: auto;
  font-size: .8rem;
  color: var(--muted);
}

.map figcaption b::before {
  content: "↑ ";
  color: var(--glow);
}

.map p b::after {
  content: " →";
  color: var(--glow);
}

.map em {
  font-style: normal;
  font-weight: 700;
  color: color-mix(in srgb, var(--c) 65%, #fff);
}

.plot {
  display: block;
  width: 100%;
  height: auto;
  overflow: visible;
}

.plot .logo {
  width: 48px;
  height: 48px;
}

.plot .grid {
  stroke: rgb(255 255 255/.05);
}

.plot .axes {
  stroke: rgb(255 255 255/.22);
  stroke-linecap: round;
}

.plot .edge,
.plot .axes,
.plot .cross {
  fill: none;
}

.plot .edge {
  stroke-width: 1.8;
  stroke-linejoin: round;
  stroke-linecap: round;
}

.plot .halo {
  stroke: var(--glow);
  stroke-width: 7;
  stroke-opacity: .16;
}

.plot .cross {
  stroke: color-mix(in srgb, var(--c) 60%, #fff);
  stroke-dasharray: 2 3;
}

.true line {
  stroke: color-mix(in srgb, var(--c) 60%, #fff);
  stroke-opacity: .55;
}

.true circle {
  fill: color-mix(in srgb, var(--c) 60%, #fff);
  stroke: #14101f;
}

.chip > rect {
  fill: #14101f;
  stroke: rgb(255 255 255/.2);
}

.edged .chip > rect {
  stroke: #e6dcff;
  stroke-width: 1.8;
  filter: drop-shadow(0 0 4px var(--glow));
}

.plot a:not(.edged) .chip {
  opacity: .82;
}

.busy .plot a:not(.hot) .chip {
  opacity: .35;
}

.plot a.hot .chip {
  opacity: 1;
  transform: scale(1.22);
}

.plot a.hot .chip > rect {
  stroke: #fff;
}

.plot a:focus {
  outline: none;
}

@media (prefers-reduced-motion:no-preference) {
  .chip {
    transition: transform .18s cubic-bezier(.3, 1.8, .5, 1), opacity .18s;
    animation: map-drop .34s cubic-bezier(.2, 1.5, .4, 1) calc(.25s + var(--i) * 45ms) backwards;
  }

  .plot .edge {
    stroke-dasharray: 1 1;
    animation: map-draw 1s cubic-bezier(.6, 0, .2, 1);
  }

  .plot .shade {
    animation: map-shade .6s ease-out .6s backwards;
  }

  @keyframes map-draw {
    from { stroke-dashoffset: 1; }
  }

  @keyframes map-shade {
    from { opacity: 0; }
  }

  @keyframes map-drop {
    from { transform: scale(0); }
  }
}
</style>

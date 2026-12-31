<script setup lang="ts">
import { computed, ref } from 'vue'
import { useArena } from '../composables/useArena'
import { headline } from '../lib/arena'
import type { AxisId } from '../lib/types'
import { t } from '../lib/words'
import LogoMark from './LogoMark.vue'

/** Speed against one other stat. The edge joins everybody that nobody beats at both. */
const props = defineProps<{ axis: AxisId }>()
const { data } = useArena()
const [WIDE, HIGH, PAD, LOGO] = [320, 210, 24, 26]
const at = (id: AxisId) => data.axes.findIndex((a) => a.id === id)
const [x, y] = [at('peak'), at(props.axis)]
const hot = ref<string | null>(null)
const dots = computed(() => {
  const all = data.fighters.filter((f) => typeof f.loads?.[x] === 'number' && typeof f.loads[y] === 'number')
  const place = (i: number, load: number, room: number) => {
    const loads = all.map((f) => f.loads![i]!)
    const [low, high] = [Math.min(...loads), Math.max(...loads)]
    return PAD + (high === low ? 0.5 : (high - load) / (high - low)) * (room - 2 * PAD)
  }
  return all.map((f) => ({
    f, x: place(x, f.loads![x]!, WIDE), y: HIGH - place(y, f.loads![y]!, HIGH), edge: !all.some((g) => g !== f && g.loads![x]! <= f.loads![x]! && g.loads![y]! <= f.loads![y]!),
  }))
})
const edge = computed(() => dots.value.filter((d) => d.edge).toSorted((a, b) => a.x - b.x).map((d) => `${d.x.toFixed(1)},${d.y.toFixed(1)}`).join(' '))
const picked = computed(() => dots.value.find((d) => d.f.id === hot.value))
</script>

<template>
  <figure class="map">
    <figcaption><b>{{ t(`axis.${axis}`) }}</b><span>{{ picked ? `${picked.f.name}: ${headline(data, picked.f, y)}, ${headline(data, picked.f, x)}` : '' }}</span></figcaption>
    <svg :viewBox="`0 0 ${WIDE} ${HIGH}`" role="img" :aria-label="t('rank.maps.alt', { axis: t(`axis.${axis}`) })">
      <path class="grid" :d="`M${WIDE / 2} 0V${HIGH}M0 ${HIGH / 2}H${WIDE}`" />
      <polyline class="edge" :points="edge" />
      <a
        v-for="d in dots" :key="d.f.id" :href="`#/fighter/${d.f.lang}`" :class="{ edged: d.edge }" :aria-label="`${d.f.name}: ${headline(data, d.f, y)}, ${headline(data, d.f, x)}`"
        @pointerenter="hot = d.f.id" @pointerleave="hot = null" @focus="hot = d.f.id" @blur="hot = null"
      >
        <circle :cx="d.x" :cy="d.y" :r="LOGO * .82" />
        <svg :x="d.x - LOGO / 2" :y="d.y - LOGO / 2" :width="LOGO" :height="LOGO" viewBox="0 0 48 48"><LogoMark :fighter="d.f" :data-face="null" width="48" height="48" /></svg>
      </a>
    </svg>
    <p><span>{{ t('axis.peak') }} →</span></p>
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
  padding: .7rem .8rem .5rem;
  border: 1px solid var(--border);
  border-radius: .6rem;
  background: radial-gradient(circle at 100% 0, color-mix(in srgb, var(--glow) 24%, transparent), transparent 60%), var(--card);
}

.map figcaption {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 0 .6rem;
  min-height: 1.5rem;
  font: 600 .82rem/1.4 var(--body);
  color: var(--muted);
}

.map figcaption b {
  font: 800 1rem/1.4 var(--shout);
  text-transform: uppercase;
  color: var(--ink);
}

.map figcaption b::before {
  content: "↑ ";
}

.map svg {
  display: block;
  width: 100%;
  height: auto;
  overflow: visible;
}

.map .grid {
  stroke: var(--border);
  stroke-dasharray: 3 5;
}

.map .edge {
  fill: none;
  stroke: var(--teal);
  stroke-width: 2;
  filter: drop-shadow(0 0 5px var(--teal));
}

.map circle {
  fill: transparent;
  stroke: transparent;
  stroke-width: 2;
}

.map .edged circle {
  stroke: var(--teal);
}

.map a:hover circle,
.map a:focus-visible circle {
  fill: rgb(255 255 255/.16);
  stroke: #fff;
}

.map a:focus {
  outline: none;
}

.map p {
  margin: .3rem 0 0;
  text-align: right;
  font-size: .78rem;
  color: var(--muted);
}

@media (prefers-reduced-motion:no-preference) {
  .map circle {
    transition: fill .16s, stroke .16s;
  }

  .map .edge {
    stroke-dasharray: 900;
    animation: draw 1.1s ease-out;
  }

  @keyframes draw { from { stroke-dashoffset: 900; } }
}
</style>

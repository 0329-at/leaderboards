<script setup lang="ts">
import { computed } from 'vue'
import { sketch } from '../lib/gear'
import type { Part } from '../lib/types'

/** What a skin wears. Same box as FighterSprite: the body is the square from 40,20 to 160,140, facing right. */
const props = defineProps<{ parts?: Part[] | undefined; color?: string | undefined; side: 'back' | 'front' }>()
const shapes = computed(() => sketch(props.parts).filter(({ back }) => back === (props.side === 'back')))
</script>

<template>
  <g v-if="shapes.length" class="gear" :style="{ '--g': color }">
    <g v-for="(s, n) in shapes" :key="n" :transform="s.flip ? 'matrix(-1 0 0 1 200 0)' : undefined">
      <path :d="s.d" :class="[s.paint, s.move]" :style="s.color ? { '--g': s.color } : undefined" />
    </g>
  </g>
</template>

<style>
.gear path {
  fill: var(--g, #ddd);
  stroke: #17121f;
  stroke-width: 3;
  stroke-linejoin: round;
}

.gear .dark { fill: color-mix(in srgb, var(--g, #ddd) 45%, #000); }

.gear .glow {
  stroke: none;
  filter: drop-shadow(0 0 5px var(--g));
}

@media (prefers-reduced-motion:no-preference) {
  .gear .burn,
  .gear .sway { transform-box: fill-box; }

  .gear .burn {
    transform-origin: top;
    animation: burn .16s linear infinite alternate;
  }

  .gear .sway {
    transform-origin: 100% 20%;
    animation: sway 1.5s ease-in-out infinite alternate;
  }

  /* Hidden behind its 3D twin or its photo, it would still cost a layout every frame. */
  :is(.deep .fighter, .real, .taken) .gear path {
    animation: none;
  }

  @keyframes burn { from { transform: scaleY(.7); } to { transform: scaleY(1.15); } }
  @keyframes sway { from { transform: rotate(-5deg); } to { transform: rotate(5deg) scaleX(1.05); } }
}
</style>

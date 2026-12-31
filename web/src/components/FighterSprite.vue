<script setup lang="ts">
import type { Fighter } from '../lib/types'
import GearArt from './GearArt.vue'
import LogoMark from './LogoMark.vue'

defineProps<{ fighter: Fighter }>()
const SHOE = 'v-5a9 9 0 0 1 17-4q3 4 10 4a5 5 0 0 1 0 5z'
</script>

<template>
  <!-- The logo is the body. Limbs grow out of it, facing right, with nested joints the moves can pose. -->
  <svg class="man" :style="{ '--c': fighter.color }" viewBox="10 12 180 182" aria-hidden="true">
    <GearArt :parts="fighter.skin.wears" :color="fighter.skin.color" side="back" />
    <g class="rig">
      <g class="j ub">
        <path d="M54 90L26 110" />
        <g class="j lb"><path d="M26 110L14 86" /><circle class="glove" cx="14" cy="83" r="12" /></g>
      </g>
      <g class="j tb">
        <path d="M84 132L76 160" />
        <g class="j sb"><path d="M76 160L70 180" /><path class="shoe" :d="`M61 191${SHOE}`" /></g>
      </g>
      <g class="j tf">
        <path d="M118 132L128 159" />
        <g class="j sf"><path d="M128 159L124 180" /><path class="shoe" :d="`M115 191${SHOE}`" /></g>
      </g>
      <g class="j uf">
        <path d="M146 90L174 110" />
        <g class="j lf"><path d="M174 110L188 86" /><circle class="glove" cx="188" cy="83" r="12" /></g>
      </g>
    </g>
    <g class="core">
      <LogoMark :fighter="fighter" :data-face="null" x="40" y="20" width="120" height="120" />
      <rect x="40" y="20" width="120" height="120" rx="27.5" fill="url(#gloss)" />
      <GearArt :parts="fighter.skin.wears" :color="fighter.skin.color" side="front" />
    </g>
  </svg>
</template>

<style>
.man {
  display: block;
  width: 100%;
  height: auto;
  overflow: visible;
}

.man .logo {
  width: 120px;
  height: 120px;
  overflow: visible;
}

.man .logo rect {
  stroke: var(--side);
  stroke-width: 1.7;
}

.rig {
  fill: none;
  stroke: var(--side);
  stroke-width: 12;
  stroke-linecap: round;
  stroke-linejoin: round;
  filter: drop-shadow(0 0 1.5px #0f0d18) drop-shadow(0 0 1px #0f0d18);
}

.glove,
.shoe {
  fill: color-mix(in srgb, var(--side) 26%, #fff);
  stroke-width: 4;
}

.j,
.glove {
  --r: 0deg;
  transform-box: view-box;
}

.ub {
  transform-origin: 54px 90px;
}

.lb {
  transform-origin: 26px 110px;
}

.uf {
  transform-origin: 146px 90px;
}

.lf {
  transform-origin: 174px 110px;
}

.tb {
  transform-origin: 84px 132px;
}

.sb {
  transform-origin: 76px 160px;
}

.tf {
  transform-origin: 118px 132px;
}

.sf {
  transform-origin: 128px 159px;
}

.lf .glove {
  transform-origin: 188px 83px;
}

.p2 .rig,
.p2 .gear {
  transform: scaleX(-1);
  transform-origin: 100px 0;
}

</style>

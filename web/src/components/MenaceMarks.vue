<script lang="ts">
/** One brush-drawn letter, so it looks the same without a Japanese font. */
const GO = 'M10 25 79 18 82 72 88 71 89 84 9 91 7 78 66 73 64 34 12 39ZM80-1 88-3 95 13 87 16ZM95-6 103-8 110 8 102 11Z'
/** Where each one floats around the fighter, in percent, how big it is in rem, how far it tilts, and when it shows up. */
const MARKS = [[-20, 60, 4.4, -14, 0], [86, 48, 4.6, 9, 90], [-26, 18, 3.4, -6, 180], [70, 6, 5.4, 14, 260], [2, -24, 3.9, -18, 340], [44, -34, 3.2, 6, 420], [84, -34, 3, -8, 520], [-22, -52, 2.7, 10, 600], [98, 84, 3.2, 16, 680]] as const
</script>

<script setup lang="ts">
/** The air gets heavy around somebody who stands like that. */
</script>

<template>
  <span class="menace" aria-hidden="true">
    <svg v-for="[x, y, size, tilt, after] in MARKS" :key="after" viewBox="-6 -14 124 112" :style="{ left: `${x}%`, top: `${y}%`, width: `${size}rem`, '--tilt': `${tilt}deg`, animationDelay: `${after}ms, ${after + 260}ms` }"><path :d="GO" /></svg>
  </span>
</template>

<style>
.menace {
  position: absolute;
  inset: 0;
  pointer-events: none;
}

.menace svg {
  position: absolute;
  overflow: visible;
  transform: rotate(var(--tilt)) skewX(-8deg);
}

.menace path {
  fill: #c86bff;
  stroke: #17061f;
  stroke-width: 9;
  paint-order: stroke;
}

@media (prefers-reduced-motion:no-preference) {
  .menace svg {
    animation: menace-in .26s cubic-bezier(.2, 1.7, .4, 1) backwards, menace-loom 1.7s linear infinite;
  }

  /* It trembles on every other frame, like ink that can't sit still. */
  .menace path {
    transform-origin: 50% 50%;
    animation: menace-shake .22s steps(1) infinite;
  }

  @keyframes menace-in {
    from { opacity: 0; scale: 2.6; }
  }

  @keyframes menace-loom {
    from { translate: 0 .5rem; scale: .94; }
    70% { opacity: 1; }
    to { translate: 0 -1.3rem; scale: 1.14; opacity: 0; }
  }

  @keyframes menace-shake {
    33% { transform: translate(2px, -2px) rotate(1.5deg); }
    66% { transform: translate(-2px, 1px) rotate(-1.5deg); }
  }
}
</style>

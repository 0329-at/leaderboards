<script lang="ts">
/** Ink strokes, thick at one end and gone at the other. They never change, so every fight gets the same steady hand. */
const wobble = (n: number) => { const v = Math.sin(n * 91.7 + 3.1) * 4375.5; return v - Math.floor(v) }
const f = (n: number) => n.toFixed(1)

/** From the edge of the screen, longest in the middle, so they frame whatever sits on them. */
const dash = Array.from({ length: 19 }, (_, i) => {
  const y = 3 + i * 5.2 + wobble(i) * 3
  const long = 1000 * (0.36 + 0.5 * wobble(i + 40)) * (1 - Math.abs(y - 50) / 130)
  const thick = 0.5 + 1.5 * wobble(i + 80) ** 2
  return `M0 ${f(y - thick)} ${f(long)} ${f(y)} 0 ${f(y + thick)}Z`
}).join('')

/** From all around towards the middle, which stays clear. */
const focus = Array.from({ length: 84 }, (_, i) => {
  const a = (i + wobble(i) * 0.8) * (Math.PI / 42)
  const at = (turn: number, r: number) => `${f(500 + Math.cos(turn) * r * 1000)} ${f(500 + Math.sin(turn) * r * 1000)}`
  const wide = 0.004 + 0.016 * wobble(i + 120) ** 2
  return `M${at(a - wide, 0.78)} ${at(a, 0.4 + 0.16 * wobble(i + 160))} ${at(a + wide, 0.78)}Z`
}).join('')

const PATHS = { dash, focus }
</script>

<script setup lang="ts">
/** The lines manga draws when something moves too fast to see. */
defineProps<{ kind: keyof typeof PATHS }>()
</script>

<template>
  <svg class="lines" :class="kind" :viewBox="kind === 'dash' ? '0 0 1000 104' : '0 0 1000 1000'" preserveAspectRatio="none" aria-hidden="true"><g><path :d="PATHS[kind]" /></g></svg>
</template>

<style>
/* Only while something arrives: they flash up and are gone. Nothing moves in reduced motion, so there they never show. */
.lines {
  position: absolute;
  overflow: visible;
  fill: #fff;
  pointer-events: none;
  opacity: 0;
}

.lines.focus {
  inset: 0;
  width: 100%;
  height: 100%;
}

@media (prefers-reduced-motion:no-preference) {
  .lines.focus {
    animation: rush-in .5s linear;
  }

  /* A few frames of the same drawing, moved a little, like cheap animation on purpose. */
  .lines.focus path {
    transform-origin: 50% 50%;
    animation: redraw .24s steps(1) 2;
  }

  @keyframes rush-in {
    0% { scale: 1.7; opacity: 0; animation-timing-function: cubic-bezier(.1, .9, .3, 1); }
    30% { scale: 1; opacity: .85; }
    65% { scale: 1; opacity: .85; animation-timing-function: ease-in; }
    100% { scale: 1.35; opacity: 0; }
  }

  @keyframes redraw {
    33% { transform: rotate(1.6deg) scale(1.03); }
    66% { transform: rotate(-1.3deg) scale(.985); }
  }
}
</style>

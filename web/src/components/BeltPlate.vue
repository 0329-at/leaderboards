<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { loadBooth } from '../lib/ring'
import { calm } from '../lib/storage'
import type { Fighter } from '../lib/types'
import type { Booth, Model } from '../ring/booth'
import { BELT_VIEW } from '../ring/types'
import LogoMark from './LogoMark.vue'

/** A championship belt in its holder's colour, in 3D when there is any. A vacant one is grey, with the two who want it. */
const props = withDefaults(defineProps<{ holder: Fighter | null; rivals?: Fighter[] }>(), { rivals: () => [] })
const box = ref<HTMLElement>()
const canvas = ref<HTMLCanvasElement>()
const deep = ref(false)
let booth: Booth | null = null
let model: Model | null = null
let gone = false
let frame = 0
/** Where it points, and where it wants to: the pointer decides. */
let at = calm() ? 0 : -1
let to = 0
let card: Element | null = null
let eyes: IntersectionObserver | null = null

function draw() {
  if (!model || !canvas.value) return
  model.turn(at)
  model.draw(canvas.value)
}
function swing() {
  at += (to - at) * 0.12
  if (Math.abs(to - at) < 0.004) at = to
  draw()
  frame = at === to ? 0 : requestAnimationFrame(swing)
}
const wake = () => { if (!frame) frame = requestAnimationFrame(swing) }
function follow(e: Event) {
  if (calm()) return
  const r = card!.getBoundingClientRect()
  to = e.type === 'pointerleave' ? 0 : (((e as PointerEvent).clientX - r.left) / r.width - 0.5) * 2
  wake()
}
function make() {
  if (!booth || gone || !box.value || !canvas.value) return
  model?.drop()
  const sharp = Math.min(window.devicePixelRatio || 1, 2)
  canvas.value.width = Math.round(box.value.offsetWidth * sharp)
  canvas.value.height = Math.round(canvas.value.width * (BELT_VIEW.top - BELT_VIEW.bottom) / (BELT_VIEW.right - BELT_VIEW.left))
  model = booth.belt({ holder: props.holder, rivals: props.rivals })
  draw()
  deep.value = true
  if (at !== to) wake()
}
onMounted(() => {
  if (typeof IntersectionObserver === 'undefined') return
  card = box.value!.closest('a')
  card?.addEventListener('pointermove', follow, { passive: true })
  card?.addEventListener('pointerleave', follow)
  eyes = new IntersectionObserver(async ([e]) => {
    if (!e?.isIntersecting) return
    eyes?.disconnect()
    booth = await loadBooth()
    make()
  }, { rootMargin: '60px' })
  eyes.observe(box.value!)
})
watch(() => [props.holder?.id, props.holder?.color, ...props.rivals.map((f) => f.id)], make)
onBeforeUnmount(() => {
  gone = true
  cancelAnimationFrame(frame)
  eyes?.disconnect()
  card?.removeEventListener('pointermove', follow)
  card?.removeEventListener('pointerleave', follow)
  model?.drop()
})
</script>

<template>
  <span ref="box" class="belt" :class="{ real: deep }"><canvas ref="canvas" aria-hidden="true" /><svg :class="{ vacant: !holder }" :style="{ '--c': holder?.color ?? 'var(--border)' }" viewBox="0 0 200 84" aria-hidden="true">
    <path class="strap" d="M6 26Q100 10 194 26L188 60Q100 74 12 60Z" />
    <path class="stitch" d="M11 31Q100 15 189 31M16 55Q100 69 184 55" />
    <path class="side" d="M34 24l22-3 4 42-22-3z M166 24l-22-3-4 42 22-3z" />
    <path class="plate" d="M100 1l15 8 17-1 4 17 11 12-7 15 2 17-17 3-12 12-13-8-13 8-12-12-17-3 2-17-7-15 11-12 4-17 17 1z" />
    <circle class="ring" cx="100" cy="42" r="26" />
    <svg v-if="holder" x="80" y="22" width="40" height="40" viewBox="0 0 48 48"><LogoMark :fighter="holder" width="48" height="48" /></svg>
    <template v-else-if="rivals.length === 2">
      <svg v-for="(f, n) in rivals" :key="f.id" :x="n ? 101 : 71" y="28" width="28" height="28" viewBox="0 0 48 48"><LogoMark :fighter="f" width="48" height="48" /></svg>
    </template>
    <text v-else x="100" y="54">?</text>
  </svg></span>
</template>

<style>
.belt {
  position: relative;
  display: block;
  width: 100%;
}

.belt > svg {
  display: block;
  width: 100%;
  overflow: visible;
}

.belt > canvas {
  position: absolute;
  left: 0;
  top: 50%;
  width: 100%;
  height: auto;
  translate: 0 -50%;
  visibility: hidden;
}

.belt.real > canvas {
  visibility: visible;
}

.belt.real > svg {
  visibility: hidden;
}

.belt .logo {
  width: 48px;
  height: 48px;
}

.belt .strap {
  fill: color-mix(in srgb, var(--c) 62%, #0c0a14);
  stroke: color-mix(in srgb, var(--c) 80%, #fff);
  stroke-width: 1.5;
}

.belt .stitch {
  fill: none;
  stroke: rgb(255 255 255/.35);
  stroke-width: 1.2;
  stroke-dasharray: 4 3;
}

.belt .plate,
.belt .side {
  fill: url(#gold);
  stroke: #6e4d14;
  stroke-width: 1.2;
}

.belt .ring {
  fill: #1a1524;
  stroke: #ffe9b0;
  stroke-width: 2;
}

.belt .vacant .strap,
.belt .vacant .plate,
.belt .vacant .side,
.belt .vacant .ring {
  fill: color-mix(in srgb, var(--card) 70%, #000);
  stroke: var(--muted);
  stroke-dasharray: 5 4;
}

.belt text {
  fill: var(--muted);
  font: 900 34px/1 var(--shout);
  text-anchor: middle;
}
</style>

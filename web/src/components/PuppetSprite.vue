<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { loadBooth } from '../lib/ring'
import { calm } from '../lib/storage'
import { turn } from '../lib/turn'
import type { Fighter } from '../lib/types'
import type { Clip, Pose } from '../motion/clip'
import { createPuppet } from '../motion/puppet'
import type { Puppet } from '../motion/puppet'
import { FIGHTER_VIEW as VIEW } from '../ring/types'
import type { Booth, Model } from '../ring/booth'
import FighterSprite from './FighterSprite.vue'

/**
 * A fighter that breathes, fidgets and does what it is told. It is a real 3D one as soon as the booth is open.
 * With `body` somebody else draws it, and only hears about the poses. `solid` says they are at it.
 */
const props = withDefaults(defineProps<{ fighter: Fighter; way?: 1 | -1; reach?: () => number; body?: (p: Pose, distance: number) => void; solid?: boolean }>(), { way: 1, reach: () => 160 })
const el = ref<HTMLElement>()
const canvas = ref<HTMLCanvasElement>()
const deep = ref(false)
let puppet: Puppet | null = null
let booth: Booth | null = null
let model: Model | null = null
let last = 0
const still = calm()
let now: [Pose, number] = [{}, 0]
let seen = true
let gone = false
let eyes: IntersectionObserver | null = null

function hear(p: Pose, distance: number) {
  props.body?.(p, distance)
  now = [p, distance]
  if (!model || !seen || !canvas.value) return
  const t = performance.now()
  // Steps to the side move the picture. Everything else happens inside it.
  canvas.value.style.translate = `${((p.x ?? 0) * distance * props.way).toFixed(1)}px 0`
  model.pose({ ...p, x: 0 }, still ? 0 : Math.min(0.05, (t - last) / 1000))
  last = t
  model.draw(canvas.value)
}
function dress() {
  if (!booth || gone || !el.value || !canvas.value) return
  model?.drop()
  const unit = el.value.offsetWidth / 1.8
  const sharp = Math.min(window.devicePixelRatio || 1, 2)
  const { left, right, top, bottom } = VIEW
  canvas.value.width = Math.round((right - left) * unit * sharp)
  canvas.value.height = Math.round((top - bottom) * unit * sharp)
  model = booth.fighter(props.fighter, props.fighter.color, props.way)
  hear(...now)
  deep.value = true
}
onMounted(async () => {
  puppet = createPuppet(el.value!, props.way, props.reach, hear, () => props.solid || deep.value)
  if (!calm()) puppet.start()
  if (props.body || typeof IntersectionObserver === 'undefined') return
  const open = await loadBooth()
  await turn()
  if (!open || gone) return
  booth = open
  dress()
  eyes = new IntersectionObserver(([e]) => { seen = e?.isIntersecting ?? true }, { rootMargin: '120px' })
  eyes.observe(el.value!)
})
watch(() => [props.fighter.id, props.fighter.color], dress)
onBeforeUnmount(() => {
  gone = true
  puppet?.stop()
  eyes?.disconnect()
  model?.drop()
  model = null
})
defineExpose({
  act: (c: Clip, loop: Clip | null = null) => (calm() ? puppet?.freeze(c) : puppet?.play(c, loop)),
  reset: () => puppet?.reset(),
  /** Playing is asking for motion, so then it moves for everybody. */
  drive(by: ((dt: number) => Pose) | null) {
    puppet?.drive(by)
    if (!calm()) return
    puppet?.stop()
    if (by) puppet?.start()
  },
})
</script>

<template>
  <span ref="el" class="puppet" :class="{ real: deep }" :style="{ '--c': fighter.color }">
    <span class="art" :data-face="fighter.lang">
      <FighterSprite :fighter="fighter" />
      <slot />
    </span>
    <canvas v-if="!body" ref="canvas" class="model" aria-hidden="true" />
  </span>
</template>

<style>
.puppet {
  position: relative;
  display: block;
  --side: var(--c);
}

.art {
  position: relative;
  display: block;
  transform-origin: 50% 100%;
}

/* The view of the booth around the same box the drawing has. See FIGHTER_VIEW. */
.model {
  position: absolute;
  left: calc(50% - 97.222%);
  bottom: -11.111%;
  width: 194.444%;
  height: auto;
  pointer-events: none;
  visibility: hidden;
}

.real .model {
  visibility: visible;
}

.real .man,
.real.puppet::after {
  visibility: hidden;
}

.puppet::after {
  content: "";
  position: absolute;
  z-index: -1;
  left: 12%;
  right: 12%;
  bottom: -.45rem;
  height: .9rem;
  border-radius: 50%;
  background: rgb(6 5 12/.5);
  filter: blur(4px);
}


@supports (color:oklch(from red l c h)) {
  .puppet {
    --side: oklch(from var(--c) clamp(.64, l, .9) c h);
  }
}
</style>

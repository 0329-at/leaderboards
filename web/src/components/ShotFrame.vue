<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'

/** A picture that is taken once somebody can see it. Until then, or without 3D, what is in the slot stays. */
const props = defineProps<{ take: () => Promise<HTMLCanvasElement[] | null>; id: string }>()
const box = ref<HTMLElement>()
const shots = ref(0)
let near = false
let gone = false
let eyes: IntersectionObserver | null = null

async function load() {
  if (!near) return
  const { id } = props
  const all = await props.take()
  if (gone || !all || id !== props.id || !box.value) return
  box.value.querySelectorAll('canvas').forEach((c) => c.remove())
  for (const shot of all) {
    const copy = document.createElement('canvas')
    copy.width = shot.width
    copy.height = shot.height
    copy.getContext('2d')?.drawImage(shot, 0, 0)
    box.value.append(copy)
  }
  shots.value = all.length
}
onMounted(() => {
  if (typeof IntersectionObserver === 'undefined') return
  eyes = new IntersectionObserver(([e]) => {
    if (!e?.isIntersecting) return
    near = true
    eyes?.disconnect()
    void load()
  }, { rootMargin: '300px' })
  eyes.observe(box.value!)
})
onBeforeUnmount(() => { gone = true; eyes?.disconnect() })
watch(() => props.id, load)
</script>

<template>
  <span ref="box" class="shot" :class="{ taken: shots, two: shots > 1 }" aria-hidden="true"><slot /></span>
</template>

<style>
.shot {
  position: absolute;
  inset: 0;
  overflow: hidden;
  /* Off screen there is nothing to draw, and nothing in it moves. */
  content-visibility: auto;
}

.shot canvas {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.shot canvas + canvas {
  opacity: 0;
}

.shot.taken > :not(canvas) {
  visibility: hidden;
}

@media (prefers-reduced-motion:no-preference) {
  .shot canvas {
    animation: develop .5s ease-out;
    transition: opacity .12s, transform .5s cubic-bezier(.2, .9, .3, 1);
  }

  @keyframes develop {
    from { filter: brightness(2.6) saturate(0); clip-path: inset(0 0 100% 0); }
  }
}
</style>

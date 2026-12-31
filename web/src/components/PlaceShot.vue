<script setup lang="ts">
import { place } from '../lib/stills'
import SceneArt from './SceneArt.vue'
import ShotFrame from './ShotFrame.vue'

/** One of the places to fight, with nobody in it. */
const props = defineProps<{ stage: number; w: number; h: number }>()
</script>

<template>
  <ShotFrame :id="`${stage}`" :take="() => place(props.stage, props.w, props.h)"><SceneArt :stage="stage" /></ShotFrame>
</template>

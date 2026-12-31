<script setup lang="ts">
import { computed } from 'vue'
import { markPaint, markParts, monogram } from '../lib/mark'
import type { Fighter } from '../lib/types'

const props = defineProps<{ fighter: Fighter }>()

const paint = computed(() => markPaint(props.fighter))
</script>

<template>
  <svg class="logo" :data-face="fighter.lang" viewBox="0 0 48 48" aria-hidden="true">
    <rect width="48" height="48" rx="11" :fill="paint.tile" />
    <g v-if="fighter.logo" transform="translate(9 9) scale(1.25)" fill-rule="evenodd"><path v-for="([fill, d], n) in markParts(fighter)" :key="n" :fill="fill" :d="d" /></g>
    <text v-else x="24" y="32" :style="{ fill: paint.ink }">{{ monogram(fighter.name) }}</text>
  </svg>
</template>

<style>
.logo {
  display: block;
}

.logo {
  width: 2.1rem;
  height: 2.1rem;
  flex: none;
}

.logo text {
  font: 800 20px/1 var(--shout);
  text-anchor: middle;
  fill: #f0ecf2;
}
</style>

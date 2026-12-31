<script setup lang="ts">
import { computed } from 'vue'
import { useArena } from '../composables/useArena'
import { team } from '../lib/arena'
import type { Fighter } from '../lib/types'

/** Which way of running the language this is. Silent when there is only one. */
const props = defineProps<{ fighter: Fighter }>()
const { data } = useArena()
const several = computed(() => team(data, props.fighter).length > 1)
</script>

<template>
  <span v-if="several" class="skin-tag" :style="{ '--g': fighter.skin.color }">
    <svg v-if="fighter.skin.badge" viewBox="0 0 24 24" aria-hidden="true"><path fill-rule="evenodd" :d="fighter.skin.badge.path" /></svg><i v-else />{{ fighter.skin.name }}
  </span>
</template>

<style>
.skin-tag {
  display: inline-flex;
  align-items: center;
  gap: .3rem;
  max-width: 100%;
  font: 600 .74rem/1.3 var(--body);
  letter-spacing: 0;
  text-transform: none;
  white-space: nowrap;
  color: color-mix(in srgb, var(--g, #fff) 48%, #fff);
}

.skin-tag svg {
  width: .95rem;
  height: .95rem;
  fill: currentcolor;
}

.skin-tag i {
  width: .55rem;
  height: .55rem;
  rotate: 45deg;
  background: var(--g, #fff);
}
</style>

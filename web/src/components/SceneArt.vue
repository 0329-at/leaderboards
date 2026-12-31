<script setup lang="ts">
defineProps<{ stage: number }>()
</script>

<template>
  <svg class="scene" viewBox="0 0 640 300" preserveAspectRatio="xMidYMax slice" aria-hidden="true">
    <use :href="`#scene${stage}`" width="640" height="300" />
  </svg>
</template>

<style>
.scene {
  display: block;
}
</style>

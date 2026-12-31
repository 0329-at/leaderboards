<script setup lang="ts">
import scenes from '../art/scenes.svg?raw'

const symbols = scenes.replace(/^[^]*?<svg[^>]*>|<\/svg>\s*$/g, '')
</script>

<template>
  <!-- Shared art. Every stage is drawn once here and reused by reference. -->
  <svg width="0" height="0" class="defs" aria-hidden="true">
    <linearGradient id="gloss" x1="0" y1="0" x2=".25" y2="1">
      <stop offset="0" stop-color="#fff" stop-opacity=".34" />
      <stop offset=".42" stop-color="#fff" stop-opacity=".05" />
      <stop offset="1" stop-color="#000" stop-opacity=".22" />
    </linearGradient>
    <linearGradient id="gold" x1="0" y1="0" x2=".3" y2="1">
      <stop offset="0" stop-color="#fff0b8" />
      <stop offset=".38" stop-color="#e6b144" />
      <stop offset=".62" stop-color="#b77f22" />
      <stop offset="1" stop-color="#f3cf73" />
    </linearGradient>
    <g v-html="symbols" />
  </svg>
</template>

<style>
.defs {
  position: absolute;
}
</style>

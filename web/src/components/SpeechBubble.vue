<script setup lang="ts">
import type { Corner } from '../lib/types'

defineProps<{ corner: Corner; line: string }>()
</script>

<template>
  <!-- Decoration: the call and the play by play already say what happened. -->
  <Transition name="speak">
    <p v-if="line" :key="line" class="bubble" :class="`from${corner + 1}`" aria-hidden="true"><span>{{ line }}</span></p>
  </Transition>
</template>

<style>
.bubble {
  grid-row: 3;
  grid-column: 1;
  z-index: 6;
  align-self: end;
  justify-self: center;
  position: relative;
  margin: 0 0 14.6rem;
  width: max-content;
  max-width: min(100%, 15rem);
  color: #1b1726;
  font: 600 .95rem/1.25 var(--body);
  text-align: center;
  text-wrap: balance;
  pointer-events: none;
  filter: drop-shadow(0 .3rem .7rem rgb(0 0 0/.45));
}

.bubble span {
  display: block;
  padding: .5rem .85rem .55rem;
  border-radius: 1rem;
  background: #f1edf8;
}

.bubble::after {
  content: "";
  position: absolute;
  top: calc(100% - 1px);
  left: 54%;
  width: 1.1rem;
  height: .9rem;
  background: #f1edf8;
  clip-path: polygon(0 0, 100% 0, 10% 100%);
}

.from2 {
  grid-column: 3;
}

.from2::after {
  left: auto;
  right: 54%;
  transform: scaleX(-1);
}

@media (max-width:54rem) {
  .bubble {
    margin-bottom: 9.6rem;
    font-size: .8rem;
    max-width: 10.5rem;
  }

  .from2 {
    grid-column: 2;
  }
}

@media (prefers-reduced-motion:no-preference) {
  .speak-enter-active {
    transform-origin: 54% 120%;
    animation: speak .34s cubic-bezier(.2, 1.7, .4, 1);
  }

  .speak-leave-active {
    position: absolute;
    transform-origin: 54% 120%;
    transition: scale .14s ease-in, opacity .14s;
  }

  .speak-leave-to {
    scale: .7;
    opacity: 0;
  }

  @keyframes speak {
    from { scale: .2; rotate: -9deg; opacity: 0; }
  }
}
</style>

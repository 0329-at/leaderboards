<script setup lang="ts">
import { useArena } from '../composables/useArena'

const { toast } = useArena()
</script>

<template>
  <div role="status">
    <Transition name="toast"><p v-if="toast" :key="toast.title" class="toast"><b>{{ toast.title }}</b>{{ toast.text }}</p></Transition>
  </div>
</template>

<style>
.toast {
  position: fixed;
  z-index: 20;
  right: 1.2rem;
  bottom: 1.2rem;
  margin: 0;
  padding: .8rem 1.1rem .85rem;
  max-width: 21rem;
  background: linear-gradient(120deg, color-mix(in srgb, var(--glow) 34%, var(--card)), var(--card) 60%);
  border: 1px solid var(--teal);
  border-left-width: .3rem;
  border-radius: .4rem;
  box-shadow: 0 .8rem 2.4rem rgb(0 0 0/.55), 0 0 1.4rem color-mix(in srgb, var(--glow) 45%, transparent);
  color: var(--muted);
  font-size: .9rem;
  line-height: 1.4;
}

.toast[hidden] {
  display: none;
}

.toast b {
  display: block;
  color: var(--ink);
  font: 800 1.05rem/1.3 var(--shout);
}

@media (prefers-reduced-motion:no-preference) {
  .toast-leave-active {
    animation: toast .22s ease-in reverse!important;
  }

  .toast {
    animation: toast .35s cubic-bezier(.2, 1.2, .4, 1);
  }

  @keyframes toast {
    from {
      transform: translateX(110%);
    }
  }
}
</style>

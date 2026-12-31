<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useArena } from '../composables/useArena'
import { called } from '../lib/arena'
import { copy } from '../lib/storage'
import { t } from '../lib/words'
import PlayPad from './PlayPad.vue'

const { picks, corner, bout, play, shuffle, remember, announce } = useArena()
const label = computed(() => t(({ idle: 'controls.fight', running: 'controls.skip', done: 'controls.rematch' } as const)[bout.status.value]))
const bar = ref<HTMLElement>()
const playing = computed(() => play.status.value !== 'off')
/** Whoever just watched their language lose gets an offer. */
const grudge = computed(() => {
  const winner = bout.outcome.value?.winner ?? null
  if (winner === null) return null
  const loser = winner ? 0 : 1
  return { winner: called(picks[winner], picks[loser]), loser: called(picks[loser], picks[winner]) }
})

async function share() {
  remember()
  if (await copy(window.location.href)) announce(t('share.done'), t('share.done.text', { one: called(picks[0], picks[1]), two: called(picks[1], picks[0]) }))
  else announce(t('share.failed'), t('share.failed.text'))
}

/** Shortcuts only work while the pointer or focus is on the game, and never while typing. */
function press(e: KeyboardEvent) {
  const key = e.key.toLowerCase()
  if (!/^[frmp]$/.test(key) || e.repeat || e.ctrlKey || e.metaKey || e.altKey) return
  if (e.target instanceof Element && e.target.closest('input[type=search],select,dialog')) return
  const game = document.querySelector('.game')
  if (!game?.matches(':hover') && !game?.contains(document.activeElement)) return
  const button = bar.value?.querySelector<HTMLElement>(`[data-key=${key.toUpperCase()}]`)
  if (!button) return
  button.classList.add('down')
  window.setTimeout(() => button.classList.remove('down'), 140)
  button.click()
}
onMounted(() => document.addEventListener('keydown', press))
onBeforeUnmount(() => document.removeEventListener('keydown', press))
</script>

<template>
  <div v-if="playing" class="controls playing"><PlayPad /></div>
  <div v-else ref="bar" class="controls">
    <button type="button" class="fight" data-key="F" aria-keyshortcuts="F" @click="bout.fight"><span :key="label">{{ label }}</span></button>
    <button type="button" class="play" :class="{ grudge }" data-key="P" aria-keyshortcuts="P" @click="play.start()">
      <span v-if="grudge" key="grudge"><small>{{ t('play.pity', grudge) }}</small>{{ t('play.revenge', grudge) }}</span>
      <span v-else key="plain">{{ t('play.start') }}</span>
    </button>
    <button type="button" class="random" data-key="R" aria-keyshortcuts="R" @click="shuffle">{{ t('controls.random') }}</button>
    <fieldset>
      <legend class="sr">{{ t('controls.who') }}</legend>
      <label class="p1"><input v-model="corner" type="radio" name="corner" :value="0">{{ t('controls.pick', { n: 1 }) }}</label>
      <label class="p2"><input v-model="corner" type="radio" name="corner" :value="1">{{ t('controls.pick', { n: 2 }) }}</label>
    </fieldset>
    <button type="button" class="share" @click="share">{{ t('controls.share') }}</button>
    <slot />
  </div>
</template>

<style>
.controls {
  grid-column: 1/-1;
  display: flex;
  flex-wrap: wrap;
  gap: .6rem;
  align-items: center;
  padding: .7rem .9rem .85rem;
  border-top: 3px solid var(--border);
}

.controls[hidden] {
  display: none;
}

.controls fieldset {
  border: 0;
  margin: 0;
  padding: 0;
  display: flex;
  gap: .4rem;
}

.controls fieldset label {
  display: flex;
  align-items: center;
  gap: .45rem;
  border: 2px solid var(--border);
  padding: 0 .7rem;
  min-height: 2.75rem;
  color: var(--ink);
  font-weight: 700;
  cursor: pointer;
}

.controls fieldset input {
  width: auto;
  min-height: 0;
  margin: 0;
  accent-color: var(--teal);
}

.controls .p1:has(:checked) {
  border-color: var(--one);
}

.controls .p2:has(:checked) {
  border-color: var(--two);
}

.play span {
  display: inline-grid;
  line-height: 1.15;
  vertical-align: middle;
  text-align: left;
}

.play small {
  font: 600 .72rem/1.2 var(--body);
  text-transform: none;
  letter-spacing: 0;
  opacity: .85;
}

.play.grudge {
  --plate: #a8650f;
}

/* One row on a laptop, also with the longer line about losing, and in languages with longer words. */
@media (min-width:76.01rem) and (max-width:100rem) {
  .controls {
    gap: .4rem;
    padding-inline: .7rem;
  }

  .controls fieldset label {
    padding: 0 .5rem;
  }

  .controls .fight {
    padding-inline: 1.4rem;
  }

  .controls .stages {
    gap: .25rem;
  }

  .controls .stages button {
    width: 3.6rem;
  }

  .controls .stages span {
    font-size: .5rem;
  }

  .controls:has(.grudge) > [data-key]::after,
  :root:not([lang=en]) .controls > [data-key]::after {
    display: none;
  }
}

@media (max-width:76rem) {
  .controls {
    grid-row: 2;
  }
}

@media (max-width:54rem) {
  .controls {
    grid-row: 3!important;
  }

  .controls fieldset {
    flex: 1 1 100%;
    order: 3;
  }

  .controls fieldset label {
    flex: 1;
  }
}

.controls {
  border-top: 1px solid var(--border);
  background: linear-gradient(180deg, color-mix(in srgb, var(--glow) 9%, var(--card)), var(--card));
}

.controls fieldset label {
  background: var(--bg);
}

.controls .p1:has(:checked) {
  box-shadow: inset 0 0 1rem color-mix(in srgb, var(--one) 30%, transparent), 0 0 .8rem color-mix(in srgb, var(--one) 35%, transparent);
}

.controls .p2:has(:checked) {
  box-shadow: inset 0 0 1rem color-mix(in srgb, var(--two) 30%, transparent), 0 0 .8rem color-mix(in srgb, var(--two) 35%, transparent);
}

@media (hover:hover) {
  .controls fieldset label:hover {
    border-color: var(--teal);
    box-shadow: 0 0 .9rem color-mix(in srgb, var(--teal) 40%, transparent);
  }
}

@media (prefers-reduced-motion:no-preference) {
  .controls label {
    transition: border-color .16s, box-shadow .16s, background-color .16s, transform .16s;
  }

  .fight span {
    display: inline-block;
    animation: turn .3s cubic-bezier(.2, 1.5, .4, 1);
  }

  .play.grudge {
    animation: beg 1.6s ease-in-out 1.2s 3;
  }

  @keyframes beg {
    50% { --halo: 1.6rem; scale: 1.04; }
  }

  @keyframes turn {
    from { transform: perspective(12rem) rotateX(90deg); }
  }
}
</style>

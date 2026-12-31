<script setup lang="ts">
import { nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useArena } from '../composables/useArena'
import type { Button } from '../composables/usePlay'
import { t } from '../lib/words'

/** The controls while somebody plays: keys on a keyboard, buttons under two thumbs on a phone. */
const { play, leave } = useArena()
const KEYS: Record<string, Button> = {
  KeyA: 'left', KeyD: 'right', KeyW: 'up', KeyS: 'down', ArrowLeft: 'left', ArrowRight: 'right', ArrowUp: 'up', ArrowDown: 'down',
  KeyJ: 'punch', KeyK: 'kick', KeyL: 'special', KeyZ: 'punch', KeyX: 'kick', KeyC: 'special', Space: 'up',
}
const LEGEND = [
  { keys: ['A', 'D'], does: 'play.move' }, { keys: ['W'], does: 'play.jump' }, { keys: ['S'], does: 'play.crouch' },
  { keys: ['J'], does: 'play.punch' }, { keys: ['K'], does: 'play.kick' }, { keys: ['L'], does: 'play.special' },
] as const
const bar = ref<HTMLElement>()
const typing = (e: KeyboardEvent) => e.target instanceof Element && !!e.target.closest('input:not([type=radio]),select,textarea,dialog')

function key(e: KeyboardEvent) {
  const down = e.type === 'keydown'
  const button = KEYS[e.code]
  if (!down && button) play.hold(button, false)
  if (!down || e.ctrlKey || e.metaKey || e.altKey || typing(e)) return
  if (e.code === 'Escape') return leave()
  // Once it is over, the space bar belongs to the buttons again.
  if (!button || play.status.value === 'done') return
  e.preventDefault()
  if (!e.repeat) play.hold(button, true)
}

/** One thumb slides around the cross. Where it is says which way to go. */
function steer(e: PointerEvent) {
  const el = e.currentTarget as HTMLElement
  if (e.type === 'pointerdown') el.setPointerCapture?.(e.pointerId)
  else if (!el.hasPointerCapture?.(e.pointerId)) return
  const box = el.getBoundingClientRect()
  const x = (e.clientX - box.left) / box.width - 0.5
  const y = (e.clientY - box.top) / box.height - 0.5
  const ways: [Button, boolean][] = [['left', x < -0.14], ['right', x > 0.14], ['up', y < -0.2], ['down', y > 0.2]]
  for (const [way, on] of ways) play.hold(way, on)
}
function letGo() { for (const way of ['left', 'right', 'up', 'down'] as const) play.hold(way, false) }

onMounted(() => {
  for (const kind of ['keydown', 'keyup'] as const) window.addEventListener(kind, key)
  window.addEventListener('blur', play.release)
  // Both the fighters and the buttons have to be in sight. The buttons are the lower of the two.
  document.querySelector('.stage')?.scrollIntoView?.({ block: 'nearest' })
  bar.value?.scrollIntoView?.({ block: 'nearest' })
  bar.value?.focus({ preventScroll: true })
})
onBeforeUnmount(() => {
  for (const kind of ['keydown', 'keyup'] as const) window.removeEventListener(kind, key)
  window.removeEventListener('blur', play.release)
})
// The button that was pressed to play again is gone now, so the bar takes the focus.
watch(play.status, async (now, was) => {
  if (was !== 'done' || now === 'off') return
  await nextTick()
  bar.value?.focus({ preventScroll: true })
})
</script>

<template>
  <div ref="bar" class="pad" tabindex="-1" role="group" :aria-label="t('play.controls')">
    <ul class="legend">
      <li v-for="{ keys, does } in LEGEND" :key="does"><kbd v-for="k in keys" :key="k">{{ k }}</kbd> {{ t(does) }}</li>
      <li class="hint">{{ t('play.hint') }}</li>
    </ul>
    <div class="touch" aria-hidden="true">
      <div class="cross" @pointerdown.prevent="steer" @pointermove="steer" @pointerup="letGo" @pointercancel="letGo"><i /><i /><i /><i /></div>
      <div class="fists">
        <b
          v-for="b in (['punch', 'kick', 'special'] as const)" :key="b" :class="[`go-${b}`, { full: b === 'special' && play.meter[play.me.value] >= 100 }]"
          @pointerdown.prevent="play.hold(b, true)" @pointerup="play.hold(b, false)" @pointercancel="play.hold(b, false)" @pointerleave="play.hold(b, false)"
        >{{ t(`play.${b}`) }}</b>
      </div>
    </div>
    <button type="button" class="quit" @click="leave">{{ t('play.quit') }}</button>
  </div>
</template>

<style>
.pad {
  flex: 1;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: .6rem 1rem;
  outline: 0;
}

.legend {
  list-style: none;
  flex: 1;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: .4rem 1rem;
  margin: 0;
  padding: 0;
  font-size: .86rem;
}

.legend kbd {
  display: inline-grid;
  place-items: center;
  min-width: 1.75rem;
  height: 1.75rem;
  margin-right: .15rem;
  border: 1px solid rgb(255 255 255/.2);
  border-bottom-width: 3px;
  border-radius: .35rem;
  background: linear-gradient(180deg, #3a3450, #262136);
  color: #fff;
  font: 800 .84rem/1 var(--shout);
}

.legend .hint {
  color: #bdb6cc;
}

.touch {
  display: none;
}

.cross,
.fists b {
  touch-action: none;
  user-select: none;
  -webkit-user-select: none;
  -webkit-touch-callout: none;
}

.cross {
  position: relative;
  width: 9rem;
  height: 9rem;
  border-radius: 50%;
  background: radial-gradient(circle at 50% 35%, #3a3450, #1b1729 72%);
  box-shadow: inset 0 0 0 1px rgb(255 255 255/.16), 0 .4rem 1rem rgb(0 0 0/.4);
}

.cross i {
  position: absolute;
  inset: 1rem calc(50% - .8rem) auto;
  height: 1.2rem;
  background: #d9d2ea;
  clip-path: polygon(50% 0, 100% 100%, 0 100%);
  transform-origin: 50% 3.5rem;
}

.cross i:nth-child(2) { rotate: 90deg; }
.cross i:nth-child(3) { rotate: 180deg; }
.cross i:nth-child(4) { rotate: 270deg; }

.fists {
  position: relative;
  width: 11rem;
  height: 9rem;
}

.fists b {
  position: absolute;
  display: grid;
  place-items: center;
  width: 4.9rem;
  height: 4.9rem;
  border-radius: 50%;
  background: radial-gradient(circle at 40% 28%, color-mix(in srgb, var(--b) 60%, #fff), var(--b) 45%, color-mix(in srgb, var(--b) 60%, #000));
  color: #fff;
  font: 800 .8rem/1 var(--shout);
  text-shadow: 0 1px 2px #000;
  box-shadow: 0 .3rem .7rem rgb(0 0 0/.45);
}

.fists b:active {
  scale: .92;
  filter: brightness(1.25);
}

.fists .go-punch { --b: #d8453b; left: 0; bottom: 0; }
.fists .go-kick { --b: #2f7fd6; right: 0; bottom: .7rem; }
.fists .go-special { --b: #6b6480; left: 3rem; top: -.4rem; }
.fists .go-special.full { --b: #e0a51f; box-shadow: 0 0 1.2rem #ffc648; }

@media (pointer:coarse) {
  .legend {
    display: none;
  }

  .touch {
    flex: 1 1 100%;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: .4rem .2rem;
  }

  .pad .quit {
    margin-inline: auto;
  }
}

/* The smallest phones: both thumbs still find every button. */
@media (max-width:22rem) {
  .touch > * {
    zoom: .86;
  }
}

/* A phone on its side: the game takes the whole screen, with the buttons on top of it. */
@media (pointer:coarse) and (orientation:landscape) and (max-height:34rem) {
  .show:has(.pad) {
    position: fixed;
    inset: 0;
    z-index: 60;
    margin: 0;
    display: block;
    border: 0;
    border-radius: 0;
  }

  .show:has(.pad) .feed {
    display: none;
  }

  .show:has(.pad) .stage {
    height: 100dvh;
  }

  .show:has(.pad) .cam {
    grid-template-rows: auto auto 1fr;
    height: 100%;
  }

  .show:has(.pad) .controls {
    position: absolute;
    inset: auto 0 0;
    z-index: 9;
    border: 0;
    background: none;
    pointer-events: none;
  }

  .touch {
    opacity: .8;
  }

  .touch > *,
  .pad .quit {
    pointer-events: auto;
  }

  .pad .quit {
    position: fixed;
    inset: 7rem auto auto .9rem;
    min-height: 0;
    padding: .5rem .8rem;
    font-size: .8rem;
  }

  .show:has(.end-card) .touch {
    visibility: hidden;
  }

  .end-card {
    top: 1rem;
  }
}
</style>

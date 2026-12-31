<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { useArena } from '../composables/useArena'
import { other, standing } from '../lib/arena'
import type { Corner } from '../lib/types'
import { t } from '../lib/words'
import LogoMark from './LogoMark.vue'
import PickCard from './PickCard.vue'

/** Character select: everybody in the middle, and on each side whoever that corner is looking at. */
const { data, corner, picking, aim, choose, back, cancel } = useArena()
const CORNERS: Corner[] = [0, 1]
const list = ref<HTMLUListElement>()
const cursors = reactive([{ x: 0, y: 0, w: 0, h: 0 }, { x: 0, y: 0, w: 0, h: 0 }])
const pair = computed(() => picking.value!.pair)
const ready = computed(() => picking.value!.ready)
const over = computed(() => ready.value.every(Boolean))
const tileOf = (n: Corner) => list.value?.querySelector<HTMLElement>(`[data-id="${CSS.escape(pair.value[n].lang)}"]`)

function random() {
  const pool = data.fighters.filter((f) => f.lang !== pair.value[other(corner.value)].lang)
  const f = pool[Math.floor(Math.random() * pool.length)]
  if (f) choose(f)
}
/** Arrow keys move the cursor. Up and down skip a whole row. */
function walk(e: KeyboardEvent) {
  if (e.key === 'Escape') {
    e.preventDefault()
    return back()
  }
  const tiles = [...(list.value?.querySelectorAll<HTMLElement>('.tile') ?? [])]
  if (!tiles.length || !e.key.startsWith('Arrow')) return
  e.preventDefault()
  const now = tiles.indexOf(document.activeElement as HTMLElement)
  const row = (b: HTMLElement) => b.parentElement!.offsetTop
  const across = tiles.filter((b) => row(b) === row(tiles[0]!)).length
  const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -across, ArrowDown: across }[e.key]!
  tiles[now < 0 ? 0 : Math.max(0, Math.min(tiles.length - 1, now + step))]?.focus()
}
function track() {
  if (!picking.value) return
  for (const n of CORNERS) {
    // The list item, not the button: while tiles pop in, a button only knows where it is inside its item.
    const tile = tileOf(n)?.parentElement
    cursors[n] = tile ? { x: tile.offsetLeft, y: tile.offsetTop, w: tile.offsetWidth, h: tile.offsetHeight } : { x: 0, y: 0, w: 0, h: 0 }
  }
}
const watcher = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(track)
watch(() => picking.value?.pair.map((f) => f.lang).join(), () => nextTick(track))
// The next one to pick starts from their own tile, so the arrows go on from there.
watch(corner, () => { if (picking.value) tileOf(corner.value)?.focus() }, { flush: 'post' })

onMounted(() => {
  tileOf(corner.value)?.focus()
  if (list.value) watcher?.observe(list.value)
  track()
})
onBeforeUnmount(() => watcher?.disconnect())
</script>

<template>
  <section v-if="picking" id="select" class="select" role="dialog" :aria-label="t('select.open')" @keydown="walk">
    <header>
      <p :key="corner" role="status" :class="`p${corner + 1}`">{{ over ? t('select.ready') : t('select.turn', { n: corner + 1 }) }}</p>
      <small>{{ t('select.hint') }}</small>
      <button type="button" class="shut" :aria-label="t('select.back')" :title="t('select.back')" @click="cancel">×</button>
    </header>
    <PickCard :class="{ on: corner === 0 }" :fighter="pair[0]" :rival="pair[1]" :corner="0" :ready="ready[0]" />
    <ul ref="list" class="tiles" :inert="over">
      <li v-for="(f, i) in data.fighters" :key="f.lang" :style="{ '--i': Math.min(i, 24), '--c': f.color }">
        <!-- The second click of a double click is not the other player's choice. -->
        <button type="button" class="tile" :data-id="f.lang" :aria-label="f.name" @pointerenter="$event.pointerType === 'touch' || aim(f)" @focus="aim(f)" @click="$event.detail > 1 || choose(f)">
          <LogoMark :fighter="f" /><b>{{ f.name }}</b><small v-if="f.loads">{{ standing(data, f) }}</small>
        </button>
      </li>
      <li :style="{ '--i': Math.min(data.fighters.length, 24) }"><button type="button" class="tile dice" @click="$event.detail > 1 || random()"><i>?</i><b>{{ t('controls.random') }}</b></button></li>
      <li v-for="n in CORNERS" v-show="cursors[n]!.w" :key="`c${n}`" class="cursor" :class="[`p${n + 1}`, { on: corner === n && !over, locked: ready[n] }]" :style="{ width: `${cursors[n]!.w}px`, height: `${cursors[n]!.h}px`, translate: `${cursors[n]!.x}px ${cursors[n]!.y}px` }" aria-hidden="true"><b>P{{ n + 1 }}<template v-if="ready[n]"> ✓</template></b></li>
    </ul>
    <PickCard :class="{ on: corner === 1 }" :fighter="pair[1]" :rival="pair[0]" :corner="1" :ready="ready[1]" />
  </section>
</template>

<style>
/* It lies over the ring, under the name plates, whatever is inside. */
.select {
  contain: size;
  position: relative;
  z-index: 6;
  grid-area: 2/1/-1/-1;
  justify-self: center;
  width: min(100%, 62rem);
  display: grid;
  grid-template: auto minmax(0, 1fr)/minmax(9.5rem, 1fr) minmax(0, 1.6fr) minmax(9.5rem, 1fr);
  gap: .5rem .6rem;
  margin: .5rem 0 .7rem;
  padding: .7rem;
  overflow: hidden;
  color: var(--ink);
  background: rgb(14 11 23/.94);
  border: 1px solid rgb(255 255 255/.18);
  border-radius: .6rem;
  box-shadow: 0 .6rem 2.4rem rgb(0 0 0/.5);
}

.select header {
  grid-column: 1/-1;
  display: flex;
  align-items: center;
  gap: .7rem;
}

.select header > small {
  margin-left: auto;
  color: #bdb6cd;
  font-size: .74rem;
  line-height: 1.25;
}

.select header p {
  --side: var(--one);
  margin: 0;
  padding: .4rem 1.3rem;
  background: var(--side);
  color: #14101f;
  font: 900 .95rem/1.1 var(--shout);
  text-transform: uppercase;
  clip-path: polygon(.7rem 0, 100% 0, calc(100% - .7rem) 100%, 0 100%);
}

.select header p.p2 {
  --side: var(--two);
}

.select .shut {
  width: 2rem;
  height: 2rem;
  padding: 0;
  border: 1px solid var(--border);
  border-radius: .3rem;
  background: var(--bg);
  color: var(--ink);
  font: 700 1.2rem/1 var(--body);
  cursor: pointer;
}

.tiles {
  position: relative;
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(4.7rem, 1fr));
  align-content: start;
  gap: .45rem;
  margin: 0 -.3rem;
  padding: .6rem .3rem .3rem;
  list-style: none;
  overflow: hidden auto;
  overscroll-behavior: contain;
  scrollbar-width: thin;
}

.tile {
  position: relative;
  display: grid;
  justify-items: center;
  align-content: center;
  gap: .3rem;
  width: 100%;
  height: 4.9rem;
  padding: .3rem .15rem;
  border: 0;
  background: linear-gradient(170deg, color-mix(in srgb, var(--c, #6d5fa3) 46%, #17131f), #17131f 76%);
  color: #fff;
  cursor: pointer;
  clip-path: polygon(.6rem 0, 100% 0, 100% calc(100% - .6rem), calc(100% - .6rem) 100%, 0 100%, 0 .6rem);
}

.tile .logo {
  width: 2.5rem;
  height: 2.5rem;
}

.tile b {
  max-width: 100%;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font: 800 .74rem/1.15 var(--shout);
}

.tile small {
  position: absolute;
  right: .3rem;
  top: .25rem;
  font: 700 .6rem/1 var(--shout);
  color: #d6d0e4;
}

.tile i {
  display: grid;
  place-items: center;
  height: 2.5rem;
  font: italic 900 2.1rem/1 var(--shout);
  color: var(--teal);
}

.tile:focus-visible {
  outline: 0;
}

.cursor {
  --side: var(--one);
  position: absolute;
  left: 0;
  top: 0;
  z-index: 2;
  border: 3px solid var(--side);
  box-shadow: 0 0 1rem var(--side), inset 0 0 .7rem color-mix(in srgb, var(--side) 45%, transparent);
  pointer-events: none;
}

.cursor.p2 {
  --side: var(--two);
}

.cursor b {
  position: absolute;
  left: -.2rem;
  top: -.6rem;
  padding: .1rem .4rem;
  background: var(--side);
  color: #14101f;
  font: 900 .7rem/1.1 var(--shout);
}

.cursor.p2 b {
  left: auto;
  top: auto;
  right: -.2rem;
  bottom: -.35rem;
}

.cursor:not(.on, .locked) {
  opacity: .5;
}

.cursor.on {
  z-index: 3;
}

/* The chart, the call and the chatter wait behind it. */
.picking .call,
.picking .radar,
.picking .bubble {
  visibility: hidden;
}

/* On a phone it takes the row of the chart, right under the fighters. */
@media (max-width:54rem) {
  .select {
    grid-area: 4/1/5/-1;
    grid-template: auto 11rem minmax(0, 1fr)/minmax(0, 1fr);
    height: 33rem;
    margin: 0 0 .6rem;
  }

  .select .shut {
    width: 2.75rem;
    height: 2.75rem;
  }
}

@media (max-width:54rem),
(hover:none) {
  .select header > small {
    display: none;
  }

  .select .shut {
    margin-left: auto;
  }
}

@media (prefers-reduced-motion:no-preference) {
  .select-enter-active {
    animation: sel-open .3s cubic-bezier(.2, 1, .3, 1);
  }

  .select-leave-active {
    animation: sel-open .18s cubic-bezier(.7, 0, .9, .4) reverse;
  }

  .select header p {
    animation: sel-call .3s cubic-bezier(.2, 1.5, .4, 1);
  }

  .tiles li:not(.cursor) {
    animation: sel-tile .24s cubic-bezier(.2, 1.5, .4, 1) calc(.1s + var(--i) * 16ms) backwards;
  }

  .cursor {
    transition: translate .13s cubic-bezier(.2, .9, .3, 1), width .13s, height .13s, opacity .2s;
  }

  .cursor.on::before {
    content: "";
    position: absolute;
    inset: -3px;
    box-shadow: 0 0 1.9rem color-mix(in srgb, var(--side) 60%, transparent), inset 0 0 1.4rem color-mix(in srgb, var(--side) 35%, transparent);
    opacity: 0;
    animation: sel-pulse .7s ease-in-out infinite alternate;
  }

  .tile .logo {
    transition: transform .18s cubic-bezier(.3, 1.8, .5, 1);
  }

  .tile:hover .logo,
  .tile:focus-visible .logo {
    transform: scale(1.14) rotate(-4deg);
  }

  /* It opens like a shutter, from the line between the two corners. */
  @keyframes sel-open {
    from { clip-path: inset(0 50%); opacity: .4; }
    to { clip-path: inset(0 0); }
  }

  @keyframes sel-call {
    from { scale: 1.4 .3; }
  }

  @keyframes sel-tile {
    from { transform: scale(.4); opacity: 0; }
  }

  @keyframes sel-pulse {
    to { opacity: 1; }
  }
}
</style>

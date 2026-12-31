<script setup lang="ts">
import { computed, ref } from 'vue'
import { useArena } from '../composables/useArena'
import { standing, team } from '../lib/arena'
import { t } from '../lib/words'
import LogoMark from './LogoMark.vue'

const { data, picks, choose } = useArena()
const text = ref('')
const list = ref<HTMLUListElement>()

const visible = computed(() => {
  const q = text.value.trim().toLowerCase()
  return data.fighters.filter((f) => [f.name, ...team(data, f).map((s) => s.skin.name)].some((name) => name.toLowerCase().includes(q)))
})

/** Arrow keys walk the list. On phones it is a grid, so up and down skip a whole row. */
function walk(e: KeyboardEvent) {
  const buttons = [...(list.value?.querySelectorAll('button') ?? [])]
  const now = buttons.indexOf(document.activeElement as HTMLButtonElement)
  if (now < 0) return
  const across = buttons.filter((b) => b.offsetTop === buttons[0]!.offsetTop).length
  const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -across, ArrowDown: across }[e.key]
  if (!step) return
  e.preventDefault()
  buttons[now + step]?.focus()
}
</script>

<template>
  <aside class="lobby" :aria-label="t('roster.title')">
    <h2>{{ t('roster.title') }} <small>{{ data.fighters.length }}</small></h2>
    <div class="sift">
      <label><span class="sr">{{ t('roster.find') }}</span><input v-model="text" type="search" :placeholder="t('roster.find')"></label>
    </div>
    <ul ref="list" class="roster" @keydown="walk">
      <li v-for="f in visible" :key="f.lang">
        <button type="button" :data-id="f.lang" :class="{ on1: picks[0].lang === f.lang, on2: picks[1].lang === f.lang }" @click="choose(f.id)">
          <LogoMark :fighter="f" /><span>{{ f.name }}</span><small>{{ standing(data, f) }}</small>
        </button>
      </li>
    </ul>
    <p v-if="!visible.length" class="none">{{ t('roster.none') }}</p>
    <a class="go join" :href="data.join">{{ t('roster.join') }}</a>
  </aside>
</template>

<style>
.lobby {
  position: sticky;
  top: 0;
  height: calc(100vh - 3.7rem);
  height: calc(100dvh - 3.7rem);
  display: flex;
  flex-direction: column;
  gap: .6rem;
  padding: .9rem .8rem 1rem;
  background: var(--card);
  border-right: 1px solid var(--border);
}

.lobby h2 {
  font: 800 .95rem/1.2 var(--shout);
  text-transform: uppercase;
  margin: 0;
  display: flex;
  justify-content: space-between;
}

.lobby h2 small {
  color: var(--muted);
  font-size: inherit;
}

.sift {
  display: grid;
  gap: .4rem;
}

.sift[hidden] {
  display: none;
}

.sift input,
.sift select {
  margin: 0;
  min-height: 2.4rem;
  padding: .35rem .6rem;
  font-size: .92rem;
  background: var(--bg);
}

.sift input::placeholder {
  color: var(--muted);
  opacity: 1;
}

.roster {
  list-style: none;
  margin: 0 -.3rem;
  padding: 0 .3rem;
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  overscroll-behavior: contain;
  scrollbar-width: thin;
  scrollbar-color: var(--border) transparent;
}

.roster button {
  position: relative;
  width: 100%;
  min-height: 2.9rem;
  display: grid;
  grid-template-columns: 2.1rem minmax(0, 1fr) auto;
  gap: .55rem;
  align-items: center;
  padding: .3rem .5rem;
  background: none;
  border: 2px solid transparent;
  border-radius: .5rem;
  color: var(--ink);
  font: 600 .95rem/1.2 var(--body);
  text-align: left;
  cursor: pointer;
}

.roster span {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.roster small {
  color: var(--muted);
  font-size: .7rem;
}

.roster button:hover {
  background: var(--bg);
}

.roster .on1 {
  border-color: var(--one);
  background: var(--bg);
}

.roster .on2 {
  border-color: var(--two);
  background: var(--bg);
}

.roster .on1.on2 {
  border-color: var(--one) var(--two) var(--two) var(--one);
}

.roster .on1,
.roster .on2 {
  padding-right: 1.9rem;
}

.roster .on1::before,
.roster .on2::after {
  position: absolute;
  right: 0;
  top: 0;
  bottom: 0;
  display: grid;
  place-items: center;
  width: 1.45rem;
  font: 800 .75rem/1 var(--shout);
  color: #221f29;
}

.roster .on1::before {
  content: "P1";
  background: var(--one);
}

.roster .on2::after {
  content: "P2";
  background: var(--two);
}

.roster .on1.on2::before {
  bottom: 50%;
}

.roster .on1.on2::after {
  top: 50%;
}

.none {
  margin: 0;
  color: var(--muted);
}

@media (max-width:54rem) {
  .lobby {
    position: static;
    height: auto;
    grid-row: 2;
    border: 0;
    margin: .9rem .8rem 0;
  }

  .lobby {
    grid-row: 4;
  }

  .roster {
    display: grid;
    grid-template-rows: repeat(3, auto);
    grid-auto-flow: column;
    grid-auto-columns: minmax(11rem, 1fr);
    overflow: auto hidden;
    gap: .2rem .4rem;
    padding: 3px 3px .5rem;
    margin: 0;
  }
}

.roster .on1,
.roster .on2 {
  overflow: hidden;
}

.lobby {
  background: linear-gradient(180deg, color-mix(in srgb, var(--glow) 8%, var(--card)), var(--card) 40%);
}

.sift input:focus,
.sift select:focus {
  outline: 0;
  border-color: var(--teal);
  box-shadow: 0 0 0 1px var(--teal), 0 0 1rem color-mix(in srgb, var(--teal) 40%, transparent);
}

.roster .on1 {
  box-shadow: 0 0 .8rem color-mix(in srgb, var(--one) 35%, transparent);
}

.roster .on2 {
  box-shadow: 0 0 .8rem color-mix(in srgb, var(--two) 35%, transparent);
}

@media (hover:hover) {
  .roster button:hover {
    background: radial-gradient(9rem circle at var(--mx, 20%) var(--my, 50%), color-mix(in srgb, var(--teal) 30%, transparent), transparent 75%), var(--bg);
    box-shadow: inset .22rem 0 0 var(--teal), 0 0 .9rem color-mix(in srgb, var(--teal) 24%, transparent);
  }
}

@media (prefers-reduced-motion:no-preference) {
  .roster button {
    transition: border-color .16s, box-shadow .16s, background-color .16s, transform .16s;
  }

  .roster .logo {
    transition: transform .22s cubic-bezier(.3, 1.8, .5, 1);
  }

  @media (hover:hover) {
    .roster button:hover {
      transform: translateX(.22rem);
    }

    .roster button:hover .logo {
      transform: scale(1.14) rotate(-5deg);
    }
  }

  /* Rows that match again slide back in. */
  .roster li {
    animation: file-in .28s cubic-bezier(.2, 1.1, .4, 1);
  }

  .roster .on1 .logo,
  .roster .on2 .logo {
    animation: picked .4s cubic-bezier(.3, 1.8, .5, 1);
  }

  @keyframes file-in {
    from { transform: translateX(-1.4rem); opacity: 0; }
  }

  @keyframes picked {
    from { transform: scale(1.7) rotate(18deg); }
  }
}
</style>

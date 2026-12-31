<script setup lang="ts">
import type { Route } from '../composables/useRoute'
import { TONGUES, speak, t, tongue } from '../lib/words'

defineProps<{ route: Route }>()
const TABS = [['arena', '#/'], ['rankings', '#/rankings'], ['rules', '#/rules']] as const
</script>

<template>
  <header class="bar">
    <a class="brand" href="#/">Compiler<b>Bench</b></a>
    <nav :aria-label="t('nav.main')">
      <a v-for="[page, href] in TABS" :key="page" :href="href" :aria-current="route.page === page ? 'page' : undefined">{{ t(`nav.${page}`) }}</a>
    </nav>
    <label v-if="TONGUES.length > 1" class="tongue">
      <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18M3 12h18M12 3c5 5 5 13 0 18-5-5-5-13 0-18" /></svg><span class="sr">{{ t('nav.language') }}</span>
      <select :value="tongue" @change="speak(($event.target as HTMLSelectElement).value)"><option v-for="l in TONGUES" :key="l.code" :value="l.code" :lang="l.web">{{ l.name }}</option></select>
    </label>
    <slot />
  </header>
</template>

<style>
.bar {
  position: relative;
  z-index: 10;
  display: flex;
  align-items: center;
  gap: 1.6rem;
  height: 3.6rem;
  padding: 0 1.3rem;
  background: linear-gradient(180deg, color-mix(in srgb, var(--card) 88%, #fff), var(--card));
  border-bottom: 1px solid var(--border);
}

.brand {
  font: italic 900 1.45rem/1 var(--shout);
  text-transform: uppercase;
  text-decoration: none;
  color: var(--ink);
}

.brand b {
  color: var(--teal);
  text-shadow: 0 0 1.2rem color-mix(in srgb, var(--teal) 60%, transparent);
}

.bar nav {
  display: flex;
  flex: 1;
  height: 100%;
  gap: .2rem;
}

.bar nav a {
  position: relative;
  display: grid;
  place-items: center;
  padding: 0 1.1rem;
  color: var(--muted);
  font: 700 1rem/1 var(--shout);
  text-transform: uppercase;
  text-decoration: none;
}

.bar nav a:hover,
.bar nav [aria-current] {
  color: var(--ink);
}

.bar nav a::before {
  content: "";
  position: absolute;
  inset: .55rem 0;
  z-index: -1;
  transform: skewX(-14deg) scaleX(0);
  border-radius: .3rem;
  background: color-mix(in srgb, var(--glow) 55%, transparent);
}

.bar nav a:hover::before {
  transform: skewX(-14deg);
  opacity: .5;
}

.bar nav [aria-current]::before {
  transform: skewX(-14deg);
  opacity: 1!important;
  box-shadow: 0 0 1.2rem var(--glow), inset 0 -.18rem 0 var(--teal);
}

.bar .sound {
  min-height: 2.3rem;
  padding: .3rem .8rem;
  border: 1px solid var(--border);
  border-radius: .5rem;
  background: var(--bg);
  color: var(--ink);
  font: 700 .85rem/1 var(--shout);
  text-transform: uppercase;
  cursor: pointer;
}

.bar .sound[aria-pressed=true] {
  border-color: var(--teal);
  box-shadow: 0 0 1rem color-mix(in srgb, var(--glow) 60%, transparent);
}

@media (max-width:42rem) {
  .bar {
    flex-wrap: wrap;
    height: auto;
    gap: 0 .8rem;
    padding: .6rem .8rem 0;
  }

  .brand {
    flex: 1;
  }

  .bar nav {
    order: 3;
    flex: 1 1 100%;
    height: 2.8rem;
  }

  .bar nav a {
    flex: 1;
    padding: 0;
  }
}

@media (prefers-reduced-motion:no-preference) {
  .bar nav a::before {
    transition: transform .28s cubic-bezier(.3, 1.4, .5, 1), opacity .2s, box-shadow .3s;
  }

  .bar nav a,
  .bar .sound {
    transition: color .2s, border-color .2s, box-shadow .2s;
  }
}
.tongue {
  display: flex;
  align-items: center;
  gap: .3rem;
  margin-left: auto;
  color: var(--muted);
}

.tongue + .sound {
  margin-left: 0;
}

.tongue svg {
  width: 1.05rem;
  height: 1.05rem;
  flex: none;
  fill: none;
  stroke: currentcolor;
  stroke-width: 1.7;
}

.tongue select {
  margin: 0;
  min-height: 2.2rem;
  max-width: 9.5rem;
  padding: .2rem .3rem;
  border: 1px solid transparent;
  border-radius: .35rem;
  background: none;
  color: inherit;
  font: 600 .86rem/1 var(--body);
  cursor: pointer;
}

.tongue:hover,
.tongue:focus-within {
  color: var(--ink);
}

.tongue select:hover,
.tongue select:focus-visible {
  border-color: var(--teal);
  background: color-mix(in srgb, var(--glow) 24%, transparent);
  box-shadow: 0 0 .9rem color-mix(in srgb, var(--glow) 40%, transparent);
}

.tongue option {
  background: var(--card);
  color: var(--ink);
}

@media (max-width:42rem) {
  .tongue select {
    width: 1.6rem;
    padding: 0;
    margin-left: -1.5rem;
    opacity: 0;
  }
}
</style>

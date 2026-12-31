<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useArena } from '../composables/useArena'
import { beltsOf, howOf, place } from '../lib/arena'
import { GLYPHS } from '../lib/radar'
import { quip, victory } from '../lib/showtime'
import { calm } from '../lib/storage'
import type { Corner, Fighter } from '../lib/types'
import { decimal, t } from '../lib/words'
import { VICTORIES } from '../motion/moves'
import PuppetSprite from './PuppetSprite.vue'

/** Who that is: the fighter itself, its place, its belts and something it says. */
const props = defineProps<{ fighter: Fighter; rival: Fighter; corner: Corner; ready: boolean }>()
const { data } = useArena()
const puppet = ref<InstanceType<typeof PuppetSprite>>()
const rank = computed(() => data.ladder.find((r) => r.id === props.fighter.lang))
const belts = computed(() => beltsOf(data, props.fighter))
const line = ref('')
watch(() => props.fighter.lang, () => { line.value = quip(data, props.fighter, props.rival, 'enter') }, { immediate: true })
watch(() => props.ready, (yes) => { if (yes && !calm()) puppet.value?.act((VICTORIES[victory(data, props.fighter)] ?? VICTORIES.flex!).start) })
</script>

<template>
  <article class="pick-card" :class="[`c${corner + 1}`, { ready }]" :style="{ '--c': fighter.color }">
    <div class="booth">
      <PuppetSprite ref="puppet" :key="fighter.id" :fighter="fighter" :way="corner ? -1 : 1" />
      <ul v-if="belts.length" class="holds">
        <li v-for="b in belts" :key="b.i" :title="t(`axis.${b.axis.id}.belt`)"><svg viewBox="0 0 24 24" aria-hidden="true"><path :d="GLYPHS[b.axis.id]" /></svg><span class="sr">{{ t(`axis.${b.axis.id}.belt`) }}</span></li>
      </ul>
      <b v-if="ready" class="stamp">{{ t('select.ready') }}</b>
    </div>
    <div class="intro">
      <h3>{{ fighter.name }}</h3>
      <p class="at"><b>{{ rank ? `#${place(data, fighter)}` : t('page.unranked') }}</b><span v-if="rank">{{ t('rank.score') }} {{ decimal(rank.score, 1) }}</span></p>
      <p class="with">{{ howOf(fighter) }}</p>
      <q>{{ line }}</q>
    </div>
  </article>
</template>

<style>
.pick-card {
  --side: var(--one);
  display: grid;
  grid-template-rows: minmax(0, 1fr) auto;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
  border: 2px solid color-mix(in srgb, var(--side) 45%, transparent);
  border-radius: .5rem;
  background: radial-gradient(80% 46% at 50% 34%, color-mix(in srgb, var(--c) 48%, transparent), transparent), #14101f;
}

.pick-card.c2 {
  --side: var(--two);
}

/* Whoever is not picking right now waits in the dark. */
.pick-card:not(.on, .ready) {
  opacity: .45;
}

.pick-card.on {
  border-color: var(--side);
  box-shadow: 0 0 1.2rem color-mix(in srgb, var(--side) 55%, transparent);
}

.booth {
  position: relative;
  display: grid;
  place-items: end center;
  min-height: 0;
  container-type: size;
}

.booth .puppet {
  width: min(78cqw, 80cqh);
  margin-bottom: 4cqh;
}

.pick-card .stamp {
  position: absolute;
  left: 50%;
  bottom: 8%;
  z-index: 2;
  translate: -50% 0;
  rotate: -7deg;
  padding: .15rem .8rem;
  background: var(--side);
  color: #14101f;
  font: italic 900 1.25rem/1.15 var(--shout);
  text-transform: uppercase;
  white-space: nowrap;
}

.intro {
  display: grid;
  gap: .35rem;
  padding: .6rem .8rem .7rem;
  background: rgb(9 7 15/.6);
}

.intro h3 {
  margin: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: color-mix(in srgb, var(--c) 72%, #fff);
  font: italic 900 1.5rem/1.1 var(--shout);
  text-transform: uppercase;
}

.intro p {
  margin: 0;
  color: #bdb6cd;
  font: 600 .78rem/1.25 var(--body);
}

.intro .at {
  display: flex;
  align-items: baseline;
  gap: .5rem;
}

.intro .at b {
  color: #fff;
  font: 900 1.05rem/1 var(--shout);
}

/* Always two lines, and so is the quote: the card must not jump from one language to the next. */
.intro .with {
  display: -webkit-box;
  height: 2.5em;
  overflow: hidden;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
  line-clamp: 2;
}

/* The belts hang on the wall of the booth, where they take no room. */
.booth .holds {
  position: absolute;
  left: .5rem;
  top: .5rem;
  z-index: 1;
  display: flex;
  gap: .25rem;
  margin: 0;
  padding: 0;
  list-style: none;
}

.pick-card.c2 .holds {
  left: auto;
  right: .5rem;
}

.holds li {
  display: grid;
  place-items: center;
  width: 1.35rem;
  height: 1.35rem;
  border: 1px solid #ffd977;
  border-radius: 50%;
  background: #2a2010;
}

.holds svg {
  width: .8rem;
  height: .8rem;
  fill: none;
  stroke: #ffd977;
  stroke-width: 2.2;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.intro q {
  display: -webkit-box;
  height: 2.5em;
  overflow: hidden;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  color: #f0ecf8;
  font: italic 500 .86rem/1.25 var(--body);
}

/* Side by side on a phone, and only the one you are picking. */
@media (max-width:54rem) {
  .pick-card {
    grid-template: minmax(0, 1fr)/2fr 3fr;
  }

  .pick-card:not(.on) {
    display: none;
  }

  .intro {
    align-content: center;
    overflow: hidden;
  }

  .intro q {
    height: 3.75em;
    -webkit-line-clamp: 3;
    line-clamp: 3;
  }
}

@media (prefers-reduced-motion:no-preference) {
  .pick-card {
    transition: opacity .2s, border-color .2s, box-shadow .2s;
  }

  .pick-card .stamp {
    animation: stamp-in .28s cubic-bezier(.2, 1.5, .4, 1);
  }

  @keyframes stamp-in {
    from { scale: 2.4; opacity: 0; }
  }
}
</style>

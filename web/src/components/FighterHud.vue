<script setup lang="ts">
import { computed } from 'vue'
import { useArena } from '../composables/useArena'
import type { Corner } from '../lib/types'
import { kitOf, team } from '../lib/arena'
import { t } from '../lib/words'
import SkinPicker from './SkinPicker.vue'
import MoveIcon from './MoveIcon.vue'

const props = defineProps<{ corner: Corner }>()
const { data, picks, bout, play, recolor, dress } = useArena()
const playing = computed(() => play.status.value !== 'off')
const meter = computed(() => play.meter[props.corner])

const fighter = computed(() => picks[props.corner])
const kit = computed(() => kitOf(fighter.value))
const life = computed(() => (playing.value ? play.life : bout.life.value)[props.corner])
const lit = (id: string) => (playing.value ? meter.value >= 100 && play.next[props.corner]?.id === id : bout.round.value?.attacker === props.corner && bout.round.value.special?.id === id)
/** One mark per round, seen from this corner. */
const marks = computed(() => (bout.sparring.value ? [] : data.axes.map((axis, i) => {
  const r = bout.rounds.value[i]
  const how = !r || i >= bout.landed.value ? 'open' : r.attacker === null ? 'draw' : r.attacker === props.corner ? (r.big ? 'bigwin' : 'win') : r.big ? 'bigloss' : 'loss'
  return { id: axis.id, how, title: how === 'open' ? t(`axis.${axis.id}`) : `${t(`axis.${axis.id}`)}: ${t(`result.${how}`)}` } as const
})))
</script>

<template>
  <div :class="[`p${corner + 1}`, { playing }]">
    <div class="who">
      <h2 :key="fighter.lang" class="name">{{ fighter.name }}</h2>
      <input
        type="color" class="paint" :value="fighter.color" :aria-label="t('hud.color', { name: fighter.name })" :title="t('hud.recolor', { name: fighter.name })"
        @input="recolor(fighter, ($event.target as HTMLInputElement).value)"
      >
      <SkinPicker v-if="!playing" :skins="team(data, fighter)" :on="fighter.id" :label="t('page.skins')" @pick="dress(corner, $event)" />
      <b v-if="playing && play.me.value === corner" class="you">{{ t('play.you') }}</b>
      <span v-if="playing" class="pips" aria-hidden="true"><i v-for="i in 2" :key="i" :class="{ won: play.wins[corner] >= i }" /></span>
      <button v-else-if="fighter.color !== fighter.own" type="button" class="unpaint" @click="recolor(fighter, fighter.own)">{{ t('hud.reset') }}</button>
    </div>
    <p class="life" :class="{ low: life < 35 }" role="meter" aria-valuemin="0" aria-valuemax="100" :aria-valuenow="Math.round(life)" :aria-label="t('hud.life', { name: fighter.name })">
      <!-- The pale bar hangs back for a moment, so you can see how much that one cost. -->
      <i class="cost" :style="{ width: `${life}%` }" /><i class="left" :style="{ width: `${life}%` }" /><b>{{ Math.round(life) }}</b>
    </p>
    <p v-if="playing" class="meter" :class="{ full: meter >= 100 }" role="meter" aria-valuemin="0" aria-valuemax="100" :aria-valuenow="Math.round(meter)" :aria-label="t('play.meter', { name: fighter.name })"><i :style="{ transform: `scaleX(${meter / 100})` }" /></p>
    <ol v-if="marks.length && bout.status.value !== 'idle'" class="marks">
      <li v-for="m in marks" :key="m.id" :class="m.how" :title="m.title"><span>{{ m.title }}</span></li>
    </ol>
    <ul :key="fighter.lang" class="kit" :class="{ many: kit.length > 3 }">
      <li v-for="m in kit" :key="m.id" :class="{ now: lit(m.id) }" :title="`${m.name}: ${m.feature}`">
        <MoveIcon :path="m.icon" /><span>{{ m.name }}</span>
      </li>
    </ul>
  </div>
</template>

<style>
.hud {
  grid-column: 1/-1;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1.4rem;
}

.hud > div {
  background: rgb(13 11 21/.78);
  border-radius: .6rem;
  padding: .55rem .65rem .6rem;
  min-width: 0;
}

.hud h2 {
  margin: 0 0 .4rem;
  font: italic 900 1.5rem/1.1 var(--shout);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.meter {
  height: .5rem;
  width: 62%;
  margin: .35rem 0 0;
  overflow: hidden;
  border-radius: .15rem;
  background: rgb(255 255 255/.1);
  transform: skewX(-16deg);
}

.p2 .meter {
  margin-left: auto;
  transform: skewX(16deg);
}

.meter i {
  display: block;
  height: 100%;
  background: linear-gradient(90deg, #4f8dff, #8fd0ff);
  transform-origin: left;
}

.p2 .meter i {
  transform-origin: right;
}

.meter.full i {
  background: linear-gradient(90deg, #ffc648, #fff3c4);
}

.meter.full {
  box-shadow: 0 0 .9rem #ffc648;
}

.you {
  padding: .1rem .45rem;
  border-radius: .25rem;
  background: var(--side);
  color: #14101f;
  font: 800 .74rem/1.3 var(--shout);
  text-transform: uppercase;
}

.pips {
  display: flex;
  gap: .3rem;
  margin-left: auto;
}

.p2 .pips {
  margin: 0 auto 0 0;
}

.pips i {
  width: .95rem;
  height: .95rem;
  rotate: 45deg;
  background: rgb(255 255 255/.12);
  box-shadow: inset 0 0 0 1px rgb(255 255 255/.3);
}

.pips .won {
  background: linear-gradient(135deg, #fff3c4, #ffc648);
  box-shadow: 0 0 .7rem #ffc648;
}

.marks {
  list-style: none;
  display: flex;
  gap: .28rem;
  margin: .35rem 0 0;
  padding: 0;
}

.p2 .marks {
  justify-content: flex-end;
}

.marks li {
  width: 1.5rem;
  height: .5rem;
  border-radius: .12rem;
  background: rgb(255 255 255/.12);
  transform: skewX(-16deg);
}

.marks span {
  position: absolute;
  clip-path: inset(50%);
}

.marks .win {
  background: color-mix(in srgb, var(--side) 72%, #000);
}

.marks .bigwin {
  background: linear-gradient(180deg, #fff3c4, #ffc648);
  box-shadow: 0 0 .7rem #ffc648;
}

.marks .draw {
  background: rgb(255 255 255/.34);
}

.marks .loss {
  background: none;
  box-shadow: inset 0 0 0 .1rem rgb(255 255 255/.3);
}

.marks .bigloss {
  background: repeating-linear-gradient(135deg, #ff5a4e 0 .16rem, transparent .16rem .34rem);
}

.hud .p1 h2 {
  color: var(--one);
}

.hud .p2 h2 {
  color: var(--two);
  text-align: right;
}






.kit {
  list-style: none;
  display: flex;
  gap: .3rem;
  margin: .5rem 0 0;
  padding: 0;
  min-height: 1.5rem;
}

.p2 .kit {
  justify-content: flex-end;
}

.kit li {
  display: flex;
  align-items: center;
  gap: .3rem;
  padding: .2rem .45rem;
  border: 1px solid rgb(255 255 255/.14);
  border-radius: .3rem;
  background: rgb(255 255 255/.05);
  color: #d5cfe2;
  font-size: .74rem;
  line-height: 1.2;
  white-space: nowrap;
}

.many li:not(.now) span {
  position: absolute;
  clip-path: inset(50%);
}

.kit li.now {
  color: #fff;
  border-color: currentColor;
}

.p1 .kit li.now {
  background: color-mix(in srgb, var(--one) 45%, transparent);
  box-shadow: 0 0 .8rem var(--one);
}

.p2 .kit li.now {
  background: color-mix(in srgb, var(--two) 45%, transparent);
  box-shadow: 0 0 .8rem var(--two);
}

@media (max-width:54rem) {
  .kit {
    flex-wrap: wrap;
    gap: .25rem;
  }

  .kit span {
    position: absolute;
    width: 1px;
    height: 1px;
    overflow: hidden;
    clip-path: inset(50%);
  }

  .hud {
    gap: .5rem;
  }

  .hud h2 {
    font-size: 1.15rem;
  }

  /* Thumbs are busy: only what a fight needs. */
  .hud .playing .paint,
  .hud .playing .kit li:not(.now) {
    display: none;
  }

  .hud .playing .kit span {
    position: static;
    width: auto;
    height: auto;
    clip-path: none;
  }
}

.hud > div {
  border: 1px solid rgb(255 255 255/.1);
}




.who {
  display: flex;
  align-items: center;
  gap: .5rem;
  margin-bottom: .4rem;
}

.who h2 {
  margin: 0!important;
  min-width: 0;
}

/* A narrow plate still has to hold a long name and its skins on one line. */
.hud > div {
  container-type: inline-size;
}

@container (max-width:22rem) {
  .who {
    gap: .35rem;
  }

  .who h2 {
    flex: none;
    font-size: 1.2rem;
  }

  .who .paint {
    width: 1.2rem;
    height: 1.2rem;
  }

  .hud .who .skins {
    gap: .2rem;
    margin: 0;
  }

  .who .skins button {
    padding: .1rem .35rem;
    font-size: .74rem;
  }
}

.p2 .who {
  flex-direction: row-reverse;
}

.paint {
  flex: none;
  width: 1.5rem;
  height: 1.5rem;
  min-height: 0;
  margin: 0;
  padding: 0;
  border: 2px solid rgb(255 255 255/.35);
  border-radius: 50%;
  overflow: hidden;
  cursor: pointer;
  background: none;
}

.paint::-webkit-color-swatch-wrapper {
  padding: 0;
}

.paint::-webkit-color-swatch {
  border: 0;
  border-radius: 50%;
}

.paint::-moz-color-swatch {
  border: 0;
  border-radius: 50%;
}

.paint:hover,
.paint:focus-visible {
  border-color: #fff;
  box-shadow: 0 0 .8rem currentColor;
}

.unpaint {
  border: 0;
  background: none;
  color: #c9c3d8;
  font: 600 .76rem/1 var(--body);
  text-decoration: underline;
  padding: .3rem;
  cursor: pointer;
  white-space: nowrap;
}

.unpaint:hover {
  color: #fff;
}

.life {
  position: relative;
  height: 1.05rem;
  margin: 0;
  overflow: hidden;
  border-radius: .2rem;
  background: rgb(255 255 255/.1);
  transform: skewX(-16deg);
}

.p2 .life {
  transform: skewX(16deg);
}

/* Both bars drain from the outside in. */
.life i {
  position: absolute;
  inset: 0 0 0 auto;
}

.p2 .life i {
  inset: 0 auto 0 0;
}

.life .cost {
  background: #f0dfc0;
}

.life .left {
  background: linear-gradient(180deg, color-mix(in srgb, var(--side) 58%, #fff), var(--side) 42%, color-mix(in srgb, var(--side) 66%, #000));
  box-shadow: 0 0 .8rem color-mix(in srgb, var(--side) 60%, transparent);
}

.hud .p1 {
  --side: var(--one);
}

.hud .p2 {
  --side: var(--two);
}

.life b {
  position: absolute;
  inset: 0 .55rem;
  font: 800 .78rem/1.05rem var(--shout);
  font-variant-numeric: tabular-nums;
  color: #fff;
  text-shadow: 0 0 .25rem #000, 0 0 .25rem #000;
  transform: skewX(16deg);
}

.p2 .life b {
  text-align: right;
  transform: skewX(-16deg);
}

@media (prefers-reduced-motion:no-preference) {
  .life .left {
    transition: width .16s cubic-bezier(.2, .9, .3, 1), background .4s;
  }

  .life .cost {
    transition: width .7s cubic-bezier(.5, 0, .2, 1) .45s;
  }

  .meter.full {
    animation: low .5s ease-in-out infinite alternate;
  }

  .life.low .left {
    animation: low .9s ease-in-out infinite alternate;
  }

  .hud .name {
    animation: flip-in .38s cubic-bezier(.2, 1.3, .4, 1);
  }

  .kit li {
    transition: background .25s, box-shadow .25s, color .25s, scale .25s cubic-bezier(.2, 1.6, .4, 1);
    animation: flip-in .34s cubic-bezier(.2, 1.3, .4, 1) backwards;
  }

  .kit li:nth-child(2) { animation-delay: .06s; }
  .kit li:nth-child(3) { animation-delay: .12s; }
  .kit li:nth-child(n+4) { animation-delay: .18s; }

  .kit li.now {
    scale: 1.03;
  }

  @keyframes low {
    to { filter: brightness(1.35) saturate(1.2); }
  }

  @keyframes flip-in {
    from { transform: perspective(20rem) rotateX(-80deg); opacity: 0; }
  }
}
.hud .skins {
  flex-wrap: nowrap;
  margin-left: .3rem;
}

.p2 .skins {
  margin: 0 .3rem 0 0;
}

@media (max-width:54rem) {
  .hud .who {
    flex-wrap: wrap;
    gap: .3rem .5rem;
  }

  .hud .who h2 {
    flex: 0 1 auto;
    max-width: calc(100% - 1.6rem);
    font-size: 1rem;
  }

  .hud .skins {
    order: 1;
    width: 100%;
    margin: 0;
  }

  .p2 .skins {
    justify-content: flex-end;
  }

  .hud .skins button {
    padding: .1rem .35rem;
  }
}
</style>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useArena } from '../composables/useArena'
import { progress } from '../lib/ring'
import { calm } from '../lib/storage'
import type { Corner } from '../lib/types'
import { t } from '../lib/words'
import type { Token } from '../lib/words'
import LogoMark from './LogoMark.vue'

/** What the stage shows until its first 3D frame: both fighters butting heads. It covers the stage and nothing else on the page. */
const CORNERS: Corner[] = [0, 1]
const LINES: Token[] = ['loader.0', 'loader.1', 'loader.2', 'loader.3', 'loader.4', 'loader.5']
/** Quicker than this and nobody sees a loader. The style below holds everything back for as long. */
const BLINK_MS = 150
const { picks, bout, play, picking } = useArena()
/** The drawn stage works from the start, so nobody who wants to fight, play or pick has to wait. */
const busy = computed(() => bout.status.value !== 'idle' || play.status.value !== 'off' || !!picking.value)
const up = computed(() => progress.value > 0 && progress.value < 1 && !busy.value)
let since = performance.now()
/** Gone at once: nothing was there to see yet, the 3D stage gave up, character select has its own way in, or things should keep still. */
const cut = ref(false)
watch(up, (on) => {
  if (on) since = performance.now()
  else cut.value = calm() || !progress.value || !!picking.value || performance.now() - since < BLINK_MS
})
const first = Math.floor(Math.random() * LINES.length)
/** The one it starts with comes again at the end, so the reel can go round. */
const reel = [...LINES, LINES[0]!].map((_, i) => LINES[(first + i) % LINES.length]!)
/** Letters in the longer line when a name is broken in two at its best place. That says how big it can be. */
function wide(name: string) {
  const words = name.split(' ')
  return Math.max(4, Math.min(...words.map((_, i) => Math.max(words.slice(0, i).join(' ').length, words.slice(i).join(' ').length))))
}
</script>

<template>
  <Transition name="loader" :css="!cut" :duration="420">
    <div v-if="up" class="loader" role="progressbar" :aria-label="t('loader.label')" aria-valuemin="0" aria-valuemax="100" :aria-valuenow="Math.round(progress * 100)" :style="{ '--done': progress }">
      <div v-for="n in CORNERS" :key="n" class="half" :class="`p${n + 1}`"><LogoMark :fighter="picks[n]" :data-face="null" /></div>
      <i class="crack" />
      <div v-for="n in CORNERS" :key="`c${n}`" class="champ" :class="`p${n + 1}`"><LogoMark :fighter="picks[n]" :data-face="null" /><b :style="{ '--long': wide(picks[n].name) }">{{ picks[n].name }}</b></div>
      <b class="versus"><i /><span>VS</span></b>
      <p class="gauge"><i class="p1" /><i class="p2" /></p>
      <p class="gags"><span><i v-for="(line, i) in reel" :key="i">{{ t(line) }}</i></span></p>
    </div>
  </Transition>
</template>

<style>
/* The fighter plates stay on top and keep working. */
.loader + .hud {
  position: relative;
  z-index: 8;
}

/* Everything is placed from the top, because on a phone the stage goes on below the screen. */
.loader {
  --room: min(100%, 33rem);
  --mark: clamp(6rem, 21cqw, 11.5rem);
  --reach: 10cqw;
  position: absolute;
  inset: 0;
  z-index: 7;
  overflow: hidden;
  color: #fff;
}

.loader-leave-active {
  pointer-events: none;
}

.loader .p1 {
  --side: var(--p1);
  --bright: var(--one);
  --way: 1;
}

.loader .p2 {
  --side: var(--p2);
  --bright: var(--two);
  --way: -1;
}

/* A little larger than the stage, so shaking never shows an edge. */
.loader .half,
.crack {
  position: absolute;
  inset: -1rem;
}

.loader .half {
  overflow: hidden;
  background: radial-gradient(circle, rgb(0 0 0/.2) 24%, transparent 27%) 0 0/.8rem .8rem, linear-gradient(100deg, color-mix(in srgb, var(--side) 34%, #0d0b15), color-mix(in srgb, var(--side) 92%, #0d0b15) 56%);
  clip-path: polygon(0 0, 57% 0, 43% 100%, 0 100%);
}

.loader .half.p2 {
  background: radial-gradient(circle, rgb(0 0 0/.2) 24%, transparent 27%) 0 0/.8rem .8rem, linear-gradient(280deg, color-mix(in srgb, var(--side) 34%, #0d0b15), color-mix(in srgb, var(--side) 92%, #0d0b15) 56%);
  clip-path: polygon(57% 0, 100% 0, 100% 100%, 43% 100%);
}

/* Wind from both sides, all of it blowing at the middle. */
.loader .half::before {
  content: "";
  position: absolute;
  inset: 0 -12rem;
  background: repeating-linear-gradient(97deg, transparent 0 1.6rem, rgb(255 255 255/.08) 1.6rem 1.75rem, transparent 1.75rem 3.4rem, rgb(0 0 0/.14) 3.4rem 5rem, transparent 5rem 6rem);
}

/* Its own logo, huge and faint. */
.loader .half .logo {
  position: absolute;
  left: -6%;
  top: 22%;
  width: 46cqw;
  height: 46cqw;
  rotate: -12deg;
  opacity: .16;
}

.loader .half.p2 .logo {
  left: auto;
  right: -6%;
  rotate: 12deg;
}

.loader .half rect {
  fill: none;
}

/* Where they meet. */
.crack {
  background: #fff;
  clip-path: polygon(calc(57% - .22rem) 0, calc(57% + .22rem) 0, calc(43% + .22rem) 100%, calc(43% - .22rem) 100%);
}

.champ {
  position: absolute;
  left: 25%;
  top: calc(var(--room)*.46);
  width: var(--mark);
  height: var(--mark);
  margin: calc(var(--mark)/-2);
}

.champ.p2 {
  left: 75%;
}

.champ .logo {
  width: 100%;
  height: 100%;
  border-radius: 23%;
  box-shadow: 0 0 0 .4rem #14101f, 0 .9rem 0 .4rem rgb(0 0 0/.35);
}

.champ b {
  position: absolute;
  left: 50%;
  top: calc(100% + 1.5rem);
  width: 42cqw;
  translate: -50% 0;
  text-align: center;
  text-wrap: balance;
  font: italic 900 min(4.4rem, 62cqw/var(--long))/.9 var(--shout);
  text-transform: uppercase;
  -webkit-text-stroke: .3rem #14101f;
  paint-order: stroke fill;
}

.versus {
  position: absolute;
  left: 50%;
  top: calc(var(--room)*.46);
  translate: -50% -50%;
  font: italic 900 clamp(4rem, 14cqw, 7.5rem)/1 var(--shout);
  -webkit-text-stroke: .4rem #14101f;
  paint-order: stroke fill;
}

.versus span {
  position: relative;
  display: block;
  padding-right: .08em;
}

/* Sparks, only when they hit. */
.versus i {
  position: absolute;
  left: 50%;
  top: 50%;
  width: 22rem;
  height: 22rem;
  margin: -11rem;
  opacity: 0;
  background: repeating-conic-gradient(from 8deg, #fff3c4 0 3deg, transparent 3deg 17deg, #fff 17deg 19deg, transparent 19deg 36deg);
  mask: radial-gradient(circle, transparent 34%, #000 36% 50%, transparent 70%);
}

/* A life bar that fills up. Both ends run to the middle and meet when the stage is ready. */
.gauge {
  position: absolute;
  inset: calc(var(--room) - 2.7rem) 7% auto;
  display: flex;
  gap: .2rem;
  height: 1.05rem;
  margin: 0;
  padding: .16rem;
  background: #0d0b15;
  transform: skewX(-16deg);
}

.gauge i {
  position: relative;
  flex: 1;
  overflow: hidden;
  background: rgb(255 255 255/.1);
}

.gauge i::before {
  content: "";
  position: absolute;
  inset: 0;
  background: var(--bright);
  border: 0 solid #fff;
  border-right-width: .3rem;
  transform: translateX(calc((var(--done) - 1)*100%*var(--way)));
}

.gauge .p2::before {
  border-width: 0 0 0 .3rem;
}

.gags {
  --line: 1.9rem;
  position: absolute;
  inset: calc(var(--room) - 3.3rem - var(--line)) 7% auto;
  max-width: 32rem;
  height: var(--line);
  margin: 0 auto;
  overflow: hidden;
  background: #0d0b15;
  clip-path: polygon(.6rem 0, 100% 0, calc(100% - .6rem) 100%, 0 100%);
  font: 600 1.05rem/1.25 var(--body);
}

.gags span {
  display: block;
}

.gags i {
  display: grid;
  place-content: center;
  height: var(--line);
  padding: 0 1.2rem;
  font-style: normal;
  text-align: center;
  text-wrap: balance;
}

@media (max-width:54rem) {
  .loader {
    --room: min(100%, 30rem);
    --reach: 6cqw;
  }

  .gags {
    --line: 3.1rem;
  }
}

@media (prefers-reduced-motion:reduce) {
  .loader > * {
    animation: loader-wait .15s backwards;
  }
}

@keyframes loader-wait {
  from, to { opacity: 0; }
}

@media (prefers-reduced-motion:no-preference) {
  .loader {
    --beat: 1.5s;
  }

  .loader {
    animation: loader-shake .3s .48s;
  }

  .loader :is(.half, .champ) {
    animation: loader-in .34s cubic-bezier(.5, 0, .9, .5) .15s backwards;
  }

  .loader .half::before {
    animation: loader-wind .5s linear infinite;
  }

  .crack {
    animation: loader-crack .5s ease-out .45s backwards;
  }

  .champ .logo {
    animation: loader-butt var(--beat) .7s infinite;
  }

  .versus {
    animation: loader-stamp .3s cubic-bezier(.2, 1.4, .4, 1) .45s backwards;
  }

  .versus span {
    animation: loader-jolt var(--beat) .7s infinite;
  }

  .versus i {
    animation: loader-spark var(--beat) .7s infinite;
  }

  .gauge,
  .gags {
    animation: loader-rise .3s cubic-bezier(.2, 1.2, .4, 1) .5s backwards;
  }

  .gauge i::before {
    transition: transform .6s cubic-bezier(.2, .7, .3, 1);
  }

  .gags span {
    animation: loader-reel 11.4s .6s cubic-bezier(.3, 1.4, .5, 1) infinite;
  }

  /* The bar closes, and both halves are pulled off the stage. */
  .loader-leave-active :is(.half, .champ) {
    animation: loader-out .42s cubic-bezier(.6, 0, .9, .4) forwards;
  }

  .loader-leave-active :is(.versus, .crack, .gauge, .gags) {
    animation: loader-burst .2s ease-out forwards;
  }

  @keyframes loader-in {
    from { transform: translateX(calc(-62cqw*var(--way))); }
  }

  @keyframes loader-shake {
    15% { transform: translate(-.6rem, .4rem); }
    35% { transform: translate(.5rem, -.4rem); }
    60% { transform: translate(-.3rem, -.2rem); }
    80% { transform: translate(.2rem, .15rem); }
  }

  @keyframes loader-out {
    to { transform: translateX(calc(-66cqw*var(--way))); }
  }

  @keyframes loader-wind {
    to { transform: translateX(calc(6.05rem*var(--way))); }
  }

  @keyframes loader-crack {
    from { opacity: 0; }
  }

  @keyframes loader-butt {
    0%, 72%, 100% { transform: none; }
    34% { transform: translateX(calc(-4cqw*var(--way))) rotate(calc(-12deg*var(--way))); animation-timing-function: cubic-bezier(.7, 0, 1, .6); }
    48% { transform: translateX(calc(var(--reach)*var(--way))) rotate(calc(9deg*var(--way))) scale(.88, 1.1); animation-timing-function: ease-out; }
    58% { transform: translateX(calc(-1.5cqw*var(--way))) rotate(calc(-5deg*var(--way))); }
  }

  @keyframes loader-stamp {
    from { transform: scale(3) rotate(-7deg); opacity: 0; }
  }

  @keyframes loader-jolt {
    0%, 46%, 74%, 100% { transform: none; }
    52% { transform: scale(1.32) rotate(-5deg); }
    62% { transform: scale(.94) rotate(2deg); }
  }

  @keyframes loader-spark {
    0%, 47% { transform: scale(.4); opacity: 0; }
    49% { opacity: 1; }
    70%, 100% { transform: scale(1.3) rotate(12deg); opacity: 0; }
  }

  @keyframes loader-rise {
    from { translate: 0 2rem; opacity: 0; }
  }

  /* Each line stays put, then the next one pushes it out. */
  @keyframes loader-reel {
    0%, 14.6% { transform: none; }
    16.7%, 31.2% { transform: translateY(calc(-100%*1/7)); }
    33.3%, 47.9% { transform: translateY(calc(-100%*2/7)); }
    50%, 64.6% { transform: translateY(calc(-100%*3/7)); }
    66.7%, 81.2% { transform: translateY(calc(-100%*4/7)); }
    83.3%, 97.9% { transform: translateY(calc(-100%*5/7)); }
    to { transform: translateY(calc(-100%*6/7)); }
  }

  @keyframes loader-burst {
    to { transform: scale(1.6); opacity: 0; }
  }
}
</style>

<script setup lang="ts">
import type { Special } from '../lib/bout'
import type { Corner } from '../lib/types'
import MoveIcon from './MoveIcon.vue'
import SpeedLines from './SpeedLines.vue'

/** The name of a move, flat on the screen. It rides in on speed lines from the winner's side and never lets go of the edge.
 * It runs along the bottom, because speech bubbles hang under the life bars. */
defineProps<{ corner: Corner; special: Special; big: boolean }>()
</script>

<template>
  <em class="tag" :class="[corner ? 'p2' : 'p1', { big }]">
    <SpeedLines kind="dash" />
    <span class="plate">
      <MoveIcon :path="special.move.icon" />
      <span class="words"><b>{{ special.name }}</b><small>{{ special.feature }}</small></span>
    </span>
  </em>
</template>

<style>
/* Everything is drawn for the left corner. `--way` turns it round for the right one. */
.tag {
  --way: 1;
  --side: var(--one);
  position: absolute;
  z-index: 6;
  bottom: 1.1rem;
  left: 0;
  max-width: 62%;
  font-style: normal;
  color: #fff;
  pointer-events: none;
}

.tag.p2 {
  --way: -1;
  --side: var(--two);
  left: auto;
  right: 0;
  text-align: right;
}

/* It starts outside the screen, so it can overshoot and still hold on to the edge. */
.tag .plate {
  --cut: .8rem;
  position: relative;
  display: flex;
  align-items: stretch;
  margin-left: -3rem;
  padding: 0 .2rem 0 3rem;
  background: var(--side);
  clip-path: polygon(0 0, 100% 0, calc(100% - var(--cut)) 100%, 0 100%);
}

.tag.p2 .plate {
  flex-direction: row-reverse;
  margin: 0 -3rem 0 0;
  padding: 0 3rem 0 .2rem;
  clip-path: polygon(0 0, 100% 0, 100% 100%, var(--cut) 100%);
}

.tag .icon {
  flex: none;
  align-self: center;
  width: 1.2rem;
  height: 1.2rem;
  margin: 0 .5rem;
  color: #14101f;
  stroke-width: 2.4;
}

.tag .words {
  display: grid;
  align-content: center;
  gap: .08rem;
  min-width: 0;
  margin: .14rem 0;
  padding: .32rem 1.2rem .34rem .7rem;
  background: linear-gradient(calc(90deg * var(--way)), #14101f, color-mix(in srgb, var(--side) 34%, #14101f));
  clip-path: polygon(0 0, 100% 0, calc(100% - var(--cut) * .86) 100%, 0 100%);
}

.tag.p2 .words {
  padding: .32rem .7rem .34rem 1.2rem;
  clip-path: polygon(0 0, 100% 0, 100% 100%, calc(var(--cut) * .86) 100%);
}

.tag b {
  font: italic 900 1.12rem/1.05 var(--shout);
  text-transform: uppercase;
  white-space: nowrap;
}

.tag small {
  font: 600 .72rem/1.2 var(--body);
  color: color-mix(in srgb, var(--side) 45%, #fff);
}

.tag.big b {
  font-size: 1.4rem;
}

.tag .dash {
  top: 50%;
  left: 0;
  width: 58cqw;
  height: 5.6rem;
  margin-top: -2.8rem;
  fill: color-mix(in srgb, var(--side) 22%, #fff);
}

.tag .dash g {
  transform-origin: 50% 50%;
  scale: var(--way) 1;
}

.tag.p2 .dash {
  left: auto;
  right: 0;
}

.tag.big .dash {
  width: 82cqw;
  height: 8.4rem;
  margin-top: -4.2rem;
}

@media (max-width:54rem) {
  /* At their feet, above the chart, which has the last 15rem here. */
  .tag {
    bottom: 15.4rem;
    max-width: 88%;
  }

  .tag b,
  .tag.big b {
    font-size: 1.02rem;
  }
}

@media (prefers-reduced-motion:no-preference) {
  /* The lines go first. The plate chases them in, leaning back, hits the end of its run and springs upright. */
  .tag {
    animation: tag-let-go .3s cubic-bezier(.7, -.5, .9, .5) 2.2s forwards;
  }

  .tag .dash {
    transform-origin: calc(50% - 50% * var(--way)) 50%;
    animation: tag-streak .4s linear;
  }

  .tag .dash path {
    animation: tag-shiver .14s steps(1) 2;
  }

  .tag .plate {
    transform-origin: calc(50% - 50% * var(--way)) 100%;
    animation: tag-slam .46s .07s backwards;
  }

  .tag b {
    animation: tag-wipe .2s cubic-bezier(.3, 0, .2, 1) .22s backwards;
  }

  .tag small {
    animation: tag-wipe .24s cubic-bezier(.3, 0, .2, 1) .32s backwards;
  }

  .tag .icon {
    animation: tag-stamp .3s cubic-bezier(.2, 1.7, .4, 1) .2s backwards;
  }

  /* One flash across the plate as it stops. */
  .tag .plate::after {
    content: "";
    position: absolute;
    inset: 0;
    background: linear-gradient(105deg, transparent 35%, #fff 50%, transparent 65%);
    translate: calc(101% * var(--way)) 0;
    animation: tag-glint .34s ease-out .2s backwards;
  }

  @keyframes tag-streak {
    0% { transform: translateX(calc(-100% * var(--way))) scaleX(1.4); }
    0%, 60% { opacity: .95; }
    28%, 60% { transform: none; }
    100% { transform: translateX(calc(24% * var(--way))) scaleY(.5); opacity: 0; }
  }

  @keyframes tag-shiver {
    33% { transform: translateY(2.4px) scaleX(1.08); }
    66% { transform: translateY(-2.1px) scaleX(.93); }
  }

  @keyframes tag-slam {
    0% { transform: translateX(calc(-105% * var(--way))) skewX(calc(38deg * var(--way))) scaleX(1.5); animation-timing-function: cubic-bezier(.3, 0, .5, 1); }
    42% { transform: translateX(calc(1.6rem * var(--way))) skewX(calc(-14deg * var(--way))) scaleX(1.03); animation-timing-function: ease-in-out; }
    68% { transform: translateX(calc(-.4rem * var(--way))) skewX(calc(5deg * var(--way))); animation-timing-function: ease-in-out; }
    100% { transform: none; }
  }

  @keyframes tag-wipe {
    from { clip-path: inset(0 calc(50% + 50% * var(--way)) 0 calc(50% - 50% * var(--way))); transform: translateX(calc(-1rem * var(--way))); }
    to { clip-path: inset(0); }
  }

  @keyframes tag-stamp {
    from { scale: 2.6; opacity: 0; }
  }

  @keyframes tag-glint {
    from { translate: calc(-101% * var(--way)) 0; }
  }

  @keyframes tag-let-go {
    to { transform: translateX(calc(-110% * var(--way))); }
  }
}
</style>

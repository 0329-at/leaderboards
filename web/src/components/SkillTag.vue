<script setup lang="ts">
import type { Special } from '../lib/bout'
import type { Corner } from '../lib/types'
import MoveIcon from './MoveIcon.vue'

/** The name of a move, flat on the screen. It slides in from the winner's side and never lets go of the edge. */
defineProps<{ corner: Corner; special: Special; big: boolean }>()
</script>

<template>
  <em class="tag" :class="[corner ? 'p2' : 'p1', { big }]">
    <MoveIcon :path="special.move.icon" />
    <span><b>{{ special.name }}</b><small>{{ special.feature }}</small></span>
  </em>
</template>

<style>
.tag {
  --cut: 1.1rem;
  --side: var(--one);
  position: absolute;
  z-index: 6;
  top: 35%;
  display: flex;
  align-items: stretch;
  max-width: 78%;
  font-style: normal;
  color: #fff;
  background: var(--side);
  pointer-events: none;
}

/* It starts outside the screen, so it can overshoot and still hold on to the edge. */
.tag.p1 {
  left: -3rem;
  padding: 0 .3rem 0 3rem;
  clip-path: polygon(0 0, 100% 0, calc(100% - var(--cut)) 100%, 0 100%);
}

.tag.p2 {
  --side: var(--two);
  right: -3rem;
  flex-direction: row-reverse;
  padding: 0 3rem 0 .3rem;
  text-align: right;
  clip-path: polygon(0 0, 100% 0, 100% 100%, var(--cut) 100%);
}

.tag .icon {
  flex: none;
  align-self: center;
  width: 1.7rem;
  height: 1.7rem;
  margin: 0 .75rem;
  color: #14101f;
  stroke-width: 2.4;
}

.tag span {
  display: grid;
  align-content: center;
  gap: .12rem;
  min-width: 0;
  margin: .2rem 0;
  padding: .5rem 1.6rem .5rem 1rem;
  background: linear-gradient(90deg, #14101f, color-mix(in srgb, var(--side) 34%, #14101f));
  clip-path: polygon(0 0, 100% 0, calc(100% - var(--cut) * .86) 100%, 0 100%);
}

.tag.p2 span {
  padding: .5rem 1rem .5rem 1.6rem;
  background: linear-gradient(270deg, #14101f, color-mix(in srgb, var(--side) 34%, #14101f));
  clip-path: polygon(0 0, 100% 0, 100% 100%, calc(var(--cut) * .86) 100%);
}

.tag b {
  font: italic 900 1.55rem/1 var(--shout);
  text-transform: uppercase;
  white-space: nowrap;
}

.tag small {
  font: 600 .82rem/1.2 var(--body);
  color: color-mix(in srgb, var(--side) 45%, #fff);
}

.tag.big b {
  font-size: 2.1rem;
}

@media (max-width:54rem) {
  .tag {
    top: 15.9rem;
    max-width: 92%;
  }

  .tag b,
  .tag.big b {
    font-size: 1.15rem;
  }

  .tag .icon {
    width: 1.35rem;
    height: 1.35rem;
    margin: 0 .5rem;
  }
}

@media (prefers-reduced-motion:no-preference) {
  .tag {
    --off: -100%;
    animation: hold-on .42s cubic-bezier(.2, 1.35, .4, 1), let-go .26s cubic-bezier(.6, 0, .9, .4) 2.2s forwards;
  }

  .tag.p2 {
    --off: 100%;
  }

  /* The words arrive a moment after the plate. */
  .tag b,
  .tag small {
    animation: follow .34s cubic-bezier(.2, 1, .3, 1) .12s backwards;
  }

  .tag small {
    animation-delay: .2s;
  }

  .tag .icon {
    animation: spin-in .5s cubic-bezier(.2, 1.7, .4, 1) .1s backwards;
  }

  @keyframes hold-on {
    from { transform: translateX(var(--off)); }
  }

  @keyframes let-go {
    to { transform: translateX(var(--off)); }
  }

  @keyframes follow {
    from { transform: translateX(calc(var(--off) * .3)); opacity: 0; }
  }

  @keyframes spin-in {
    from { scale: 0; rotate: -120deg; }
  }
}
</style>

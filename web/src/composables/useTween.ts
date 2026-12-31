import { onBeforeUnmount, ref, watch } from 'vue'
import { calm } from '../lib/storage'

/** Numbers that travel to their new values instead of jumping. */
export function useTween(source: () => number[], ms = 520, first = false) {
  const now = ref(first && !calm() ? source().map(() => 0) : source())
  let frame = 0
  function go() {
    cancelAnimationFrame(frame)
    const goal = source()
    if (calm() || !window.requestAnimationFrame) { now.value = goal; return }
    const from = goal.map((_, i) => now.value[i] ?? 0)
    const began = performance.now()
    const step = (t: number) => {
      const p = Math.min(1, Math.max(0, (t - began) / ms))
      const e = 1 - (1 - p) ** 4
      now.value = goal.map((v, i) => from[i]! + (v - from[i]!) * e)
      if (p < 1) frame = requestAnimationFrame(step)
    }
    frame = requestAnimationFrame(step)
  }
  watch(source, (a, b) => { if (a.length !== b.length || a.some((v, i) => v !== b[i])) go() })
  if (first) go()
  onBeforeUnmount(() => cancelAnimationFrame(frame))
  return now
}

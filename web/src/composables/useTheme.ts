import { ref, watchEffect } from 'vue'
import { keep, recall } from '../lib/storage'

/** Their names are the stage.N tokens in src/words. */
export const STAGES = [0, 1, 2, 3] as const

/** The stage is also the colour theme of the whole page. */
export function useTheme() {
  const saved = Number(recall('stage') ?? 0)
  const stage = ref(saved in STAGES ? saved : 0)
  watchEffect(() => { document.documentElement.dataset.stage = String(stage.value) })
  function pick(n: number) {
    stage.value = n
    keep('stage', String(n))
  }
  return { stage, pick }
}

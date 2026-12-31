import * as effects from './effects'
import { createEngine } from './engine'
import { spells } from './spells'
import { babble } from './voice'

/** Everything that makes a noise: the engine, and what to play on it. */
export const createBand = (ctx: AudioContext) => ({ ...createEngine(ctx), ...effects, spells, babble })
export type Band = ReturnType<typeof createBand>

// A classic script of its own, like the 3D stage. Nobody downloads it before the sound is on.
;(window as { CompilerBenchSound?: unknown }).CompilerBenchSound = createBand

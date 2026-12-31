import { Dice } from './kit.ts'

interface Entry {
  value: number
  since: number
}

/** A Map remembers the order its keys were added, so the oldest comes first. */
class Cache {
  room: number
  entries = new Map<number, Entry>()

  constructor(room: number) { this.room = room }

  get(key: number, now: number) {
    const entry = this.entries.get(key)
    if (!entry) return undefined
    this.entries.delete(key)
    if (now - entry.since >= this.room) return undefined
    this.entries.set(key, entry)
    return entry.value
  }

  put(key: number, value: number, now: number) {
    if (this.entries.size === this.room) this.entries.delete(this.entries.keys().next().value!)
    this.entries.set(key, { value, since: now })
  }
}

export const lru = (seed: number, room: number, steps: number) => {
  const dice = new Dice(seed)
  const cache = new Cache(room)
  let total = 0
  for (let now = 0; now < steps; now++) {
    const x = dice.roll()
    const key = (x >>> 8) % (room * 2)
    const value = cache.get(key, now)
    if (value === undefined) cache.put(key, x, now)
    total = (Math.imul(total, 31) + (value ?? 1)) | 0
  }
  return total
}

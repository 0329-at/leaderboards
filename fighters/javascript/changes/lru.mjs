import { Dice } from './kit.mjs'

/** A Map remembers the order its keys were added, so the oldest comes first. */
class Cache {
  constructor(room) {
    this.room = room
    this.entries = new Map()
  }

  get(key, now) {
    const entry = this.entries.get(key)
    if (!entry) return undefined
    this.entries.delete(key)
    if (now - entry.since >= this.room) return undefined
    this.entries.set(key, entry)
    return entry.value
  }

  put(key, value, now) {
    if (this.entries.size === this.room) this.entries.delete(this.entries.keys().next().value)
    this.entries.set(key, { value, since: now })
  }
}

export const lru = (seed, room, steps) => {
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

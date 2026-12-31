import { Dice } from './kit.ts'

/** A Map remembers the order its keys were added, so the oldest comes first. */
class Cache {
  room: number
  entries = new Map<number, number>()

  constructor(room: number) { this.room = room }

  get(key: number) {
    const value = this.entries.get(key)
    if (value !== undefined) {
      this.entries.delete(key)
      this.entries.set(key, value)
    }
    return value
  }

  put(key: number, value: number) {
    if (this.entries.size === this.room) this.entries.delete(this.entries.keys().next().value!)
    this.entries.set(key, value)
  }
}

export const lru = (seed: number, room: number, steps: number) => {
  const dice = new Dice(seed)
  const cache = new Cache(room)
  let total = 0
  for (let i = 0; i < steps; i++) {
    const x = dice.roll()
    const key = (x >>> 8) % (room * 2)
    const value = cache.get(key)
    if (value === undefined) cache.put(key, x)
    total = (Math.imul(total, 31) + (value ?? 1)) | 0
  }
  return total
}

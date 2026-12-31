class Cache(val room: Int) : LinkedHashMap<Int, Entry>(16, 0.75f, true) {
    override fun removeEldestEntry(eldest: Map.Entry<Int, Entry>) = size > room
}

class Entry(val value: UInt, val since: Int)

fun lru(seed: UInt, room: Int, steps: Int): UInt {
    val dice = Dice(seed)
    val cache = Cache(room)
    var total = 0u
    repeat(steps) { now ->
        val x = dice.roll()
        val key = (x shr 8).toInt() % (room * 2)
        val value = cache[key]?.takeIf { now - it.since < room }?.value
        if (value == null) {
            cache.remove(key)
            cache[key] = Entry(x, now)
        }
        total = total * 31u + (value ?: 1u)
    }
    return total
}

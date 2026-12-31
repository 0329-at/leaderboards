class Cache(val room: Int) : LinkedHashMap<Int, UInt>(16, 0.75f, true) {
    override fun removeEldestEntry(eldest: Map.Entry<Int, UInt>) = size > room
}

fun lru(seed: UInt, room: Int, steps: Int): UInt {
    val dice = Dice(seed)
    val cache = Cache(room)
    var total = 0u
    repeat(steps) {
        val x = dice.roll()
        val key = (x shr 8).toInt() % (room * 2)
        val value = cache[key]
        if (value == null) cache[key] = x
        total = total * 31u + (value ?: 1u)
    }
    return total
}

class Item(val key: Int, val id: Int)

fun sort(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val items = Array(n) { Item((dice.roll() shr 20).toInt(), it) }
    items.sortWith(compareBy({ it.key }, { -it.id }))
    return items.fold(0u) { total, item -> total * 31u + (item.id xor item.key).toUInt() }
}

fun words(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val counts = (1..n).groupingBy { dice.word() }.eachCount()
    return counts.entries.sortedBy { it.key }.sortedByDescending { it.value }.take(10)
        .fold(0u) { total, (word, count) -> total * 31u + fnv(word) + count.toUInt() }
}

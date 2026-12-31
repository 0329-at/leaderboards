fun words(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val counts = (1..n).groupingBy { dice.word() }.eachCount()
    return counts.entries.sumOf { (word, count) -> fnv(word) * (count * count).toUInt() } xor counts.size.toUInt()
}

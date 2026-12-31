val PATTERN = Regex("[a-z]+[0-9]+@[a-z]+\\.(?:com|org|net)")
val ENDS = listOf("com", "org", "net")

fun letter(dice: Dice, n: Int) = List(n) {
    val kind = dice.roll() shr 30
    buildString {
        append(dice.word())
        if (kind == 0u || kind == 2u) append(dice.roll() shr 20 and 255u)
        if (kind < 3u) append("@${dice.word()}.${if (kind == 2u) "xyz" else ENDS[(dice.roll() % 3u).toInt()]}")
    }
}.joinToString(" ")

fun regex(seed: UInt, n: Int) =
    PATTERN.findAll(letter(Dice(seed), n)).fold(0u) { total, match -> total * 31u + match.range.last.toUInt() + 1u }

fun square(dice: Dice, n: Int) = Array(n) { DoubleArray(n) { ((dice.roll() shr 8) % 1000u).toDouble() } }

fun matrix(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val a = square(dice, n)
    val b = square(dice, n)
    val turned = Array(n) { j -> DoubleArray(n) { i -> b[i][j] } }
    var total = 0u
    for (row in a) {
        for (column in turned) {
            var cell = 0.0
            for (k in row.indices) cell += row[k] * column[k]
            total = total * 31u + cell.toLong().toUInt()
        }
    }
    return total
}

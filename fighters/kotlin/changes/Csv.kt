import com.jsoizo.kotlincsv.csvReader
import com.jsoizo.kotlincsv.csvWriter

val CITIES = listOf("cairo", "lima", "oslo", "tokyo")

fun table(dice: Dice, n: Int) = csvWriter().writeAll(
    listOf(listOf("city", "note", "amount")) + List(n) {
        val city = CITIES[(dice.roll() shr 30).toInt()]
        val quoted = dice.roll() shr 31 == 1u
        var note = dice.word()
        if (quoted) note += ", \"${dice.word()}\""
        val amount = dice.roll() shr 20
        listOf(city, note, if (dice.roll() shr 29 == 0u) "n/a" else "$amount")
    },
)

fun csv(seed: UInt, n: Int): UInt {
    val sums = HashMap<String, Int>()
    val bad = mutableListOf<Int>()
    for ((row, record) in csvReader().readAll(table(Dice(seed), n)).withIndex().drop(1)) {
        val (city, note, amount) = record
        if (amount == "n/a") bad += row else sums.merge(city, amount.toInt() + note.length, Int::plus)
    }
    return (CITIES.map { sums[it] ?: 0 } + bad).fold(0u) { total, sum -> total * 31u + sum.toUInt() }
}

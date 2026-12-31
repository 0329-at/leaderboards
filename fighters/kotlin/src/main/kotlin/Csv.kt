import com.jsoizo.kotlincsv.csvReader
import com.jsoizo.kotlincsv.csvWriter

val CITIES = listOf("cairo", "lima", "oslo", "tokyo")

fun table(dice: Dice, n: Int) = csvWriter().writeAll(
    listOf(listOf("city", "note", "amount")) + List(n) {
        val city = CITIES[(dice.roll() shr 30).toInt()]
        val quoted = dice.roll() shr 31 == 1u
        var note = dice.word()
        if (quoted) note += ", \"${dice.word()}\""
        listOf(city, note, "${dice.roll() shr 20}")
    },
)

fun csv(seed: UInt, n: Int): UInt {
    val sums = HashMap<String, Int>()
    for ((city, note, amount) in csvReader().readAll(table(Dice(seed), n)).drop(1)) {
        sums.merge(city, amount.toInt() + note.length, Int::plus)
    }
    return CITIES.fold(0u) { total, city -> total * 31u + (sums[city] ?: 0).toUInt() }
}

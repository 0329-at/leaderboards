import java.time.LocalDate

fun dates(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    var total = 0u
    repeat(n) {
        val days = (dice.roll() % 40000u).toLong()
        val date = LocalDate.ofEpochDay(days)
        if (LocalDate.parse("$date").toEpochDay() != days) return 0u
        total = total * 31u + fnv("$date ${date.dayOfWeek.value}")
    }
    return total
}

import java.math.BigInteger

fun product(dice: Dice, n: Int) =
    (1..n).fold(BigInteger.ONE) { value, _ -> value * (dice.roll() or 1u).toLong().toBigInteger() }

fun bigint(seed: UInt, n: Int, rounds: Int): UInt {
    val dice = Dice(seed)
    var total = 0u
    repeat(rounds) {
        val a = product(dice, n)
        val b = product(dice, n)
        total = total * 31u + fnv((a * (b + BigInteger.ONE)).toString())
    }
    return total
}

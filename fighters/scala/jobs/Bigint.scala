package jobs

object Bigint:
  def product(dice: Dice, n: Int): BigInt =
    Iterator.fill(n)(BigInt(Integer.toUnsignedLong(dice.roll() | 1))).product

  def run(seed: Int, n: Int, rounds: Int): Int =
    val dice = Dice(seed)
    Dice.fold(Iterator.fill(rounds):
      val a = product(dice, n)
      val b = product(dice, n)
      Dice.fnv((a * (b + 1)).toString)
    )

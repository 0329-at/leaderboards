package jobs

import scala.collection.mutable

object Words:
  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val counts = mutable.HashMap[String, Int]().withDefaultValue(0)
    for _ <- 0 until n do counts(dice.word()) += 1
    counts.map((word, count) => Dice.fnv(word) * count * count).sum ^ counts.size

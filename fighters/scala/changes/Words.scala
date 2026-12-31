package jobs

import scala.collection.mutable

object Words:
  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val counts = mutable.HashMap[String, Int]().withDefaultValue(0)
    for _ <- 0 until n do counts(dice.word()) += 1
    val common = counts.toSeq.sortBy((word, count) => (-count, word)).take(10)
    Dice.fold(common.map((word, count) => Dice.fnv(word) + count))

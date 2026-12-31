package jobs

import scala.collection.mutable

object Lru:
  def run(seed: Int, room: Int, steps: Int): Int =
    val dice = Dice(seed)
    val cache = mutable.LinkedHashMap[Int, Int]()
    var total = 0
    for _ <- 0 until steps do
      val x = dice.roll()
      val key = (x >>> 8) % (room * 2)
      val found = cache.remove(key)
      cache(key) = found.getOrElse(x)
      if cache.size > room then cache -= cache.head._1
      total = total * 31 + found.getOrElse(1)
    total

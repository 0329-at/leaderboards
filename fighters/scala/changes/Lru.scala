package jobs

import scala.collection.mutable

object Lru:
  case class Entry(value: Int, since: Int)

  def run(seed: Int, room: Int, steps: Int): Int =
    val dice = Dice(seed)
    val cache = mutable.LinkedHashMap[Int, Entry]()
    var total = 0
    for now <- 0 until steps do
      val x = dice.roll()
      val key = (x >>> 8) % (room * 2)
      val found = cache.remove(key).filter(now - _.since < room)
      cache(key) = found.getOrElse(Entry(x, now))
      if cache.size > room then cache -= cache.head._1
      total = total * 31 + found.fold(1)(_.value)
    total

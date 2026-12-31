package jobs

import scala.collection.mutable

object Route:
  case class Road(to: Int, cost: Int)
  case class Stop(far: Int, at: Int)

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val roads = Array.tabulate(n): i =>
      Array.fill(4)(Road(Integer.remainderUnsigned(dice.roll(), n), 1 + (dice.roll() >>> 24))) :+ Road((i + 1) % n, 200)
    val best = Array.fill(n)(Int.MaxValue)
    best(0) = 0
    val queue = mutable.PriorityQueue(Stop(0, 0))(using (a, b) => b.far.compare(a.far))
    while queue.nonEmpty do
      val stop = queue.dequeue()
      if stop.far == best(stop.at) then
        for road <- roads(stop.at) do
          val far = stop.far + road.cost
          if far < best(road.to) then
            best(road.to) = far
            queue += Stop(far, road.to)
    Dice.fold(best)

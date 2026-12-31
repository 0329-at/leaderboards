import java.util.PriorityQueue

class Road(val to: Int, val cost: Int)

class Stop(val far: Int, val at: Int) : Comparable<Stop> {
    override fun compareTo(other: Stop) = far.compareTo(other.far)
}

fun route(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val roads = Array(n) { i ->
        Array(5) { if (it < 4) Road((dice.roll() % n.toUInt()).toInt(), 1 + (dice.roll() shr 24).toInt()) else Road((i + 1) % n, 200) }
    }
    val best = IntArray(n) { if (it == 0) 0 else Int.MAX_VALUE }
    val queue = PriorityQueue<Stop>()
    queue += Stop(0, 0)
    while (queue.isNotEmpty()) {
        val stop = queue.remove()
        if (stop.far > best[stop.at]) continue
        for (road in roads[stop.at]) {
            val far = stop.far + road.cost
            if (far >= best[road.to]) continue
            best[road.to] = far
            queue += Stop(far, road.to)
        }
    }
    return best.fold(0u) { total, far -> total * 31u + far.toUInt() }
}

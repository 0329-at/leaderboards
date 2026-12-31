package jobs

object Life:
  type Grid = Array[Array[Byte]]

  def step(grid: Grid): Grid =
    val size = grid.length
    Array.tabulate(size): y =>
      val above = grid((y + size - 1) % size)
      val row = grid(y)
      val below = grid((y + 1) % size)
      Array.tabulate(size): x =>
        val left = if x > 0 then x - 1 else size - 1
        val right = if x + 1 < size then x + 1 else 0
        val near = above(left) + above(x) + above(right) + row(left) + row(right) + below(left) + below(x) + below(right)
        if near == 3 || near == 2 && row(x) == 1 then 1.toByte else 0.toByte

  def run(seed: Int, size: Int, rounds: Int): Int =
    val dice = Dice(seed)
    val start = Array.fill(size, size)(if dice.roll() >>> 30 == 0 then 1.toByte else 0.toByte)
    val grid = Iterator.iterate(start)(step).drop(rounds).next()
    Dice.fold(grid.iterator.flatten.map(_.toInt))

package jobs

object Matrix:
  def square(dice: Dice, n: Int): Array[Array[Double]] = Array.fill(n, n)((dice.roll() >>> 8) % 1000)

  def dot(row: Array[Double], column: Array[Double]): Double =
    var sum = 0.0
    var k = 0
    while k < row.length do
      sum += row(k) * column(k)
      k += 1
    sum

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val a = square(dice, n)
    val columns = square(dice, n).transpose
    var total = 0
    for row <- a; column <- columns do total = total * 31 + dot(row, column).toLong.toInt
    total

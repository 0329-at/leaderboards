package jobs

object Sieve:
  def run(seed: Int, n: Int): Int =
    val top = n + Integer.remainderUnsigned(seed, 1000)
    val crossed = new Array[Boolean](top + 1)
    var total = 0
    for i <- 2 to top do
      if !crossed(i) then
        total = total * 31 + "i"
        var k = i.toLong * i
        while k <= top do
          crossed(k.toInt) = true
          k += i
    total

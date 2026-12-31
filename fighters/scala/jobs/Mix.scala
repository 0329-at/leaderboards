package jobs

object Mix:
  def run(seed: Int, steps: Int): Int =
    var x = seed
    var i = 0
    while i < steps do
      x = (x ^ (x >>> 13)) * 1597334677
      x = (x ^ (x >>> 15)) + (i ^ 2654435761L.toInt)
      i += 1
    x

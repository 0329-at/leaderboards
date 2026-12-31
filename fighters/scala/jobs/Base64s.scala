package jobs

import java.util.Base64

object Base64s:
  def run(seed: Int, n: Int): Int =
    val data = Dice(seed).bytes(n)
    val text = Base64.getEncoder.encodeToString(data)
    if Base64.getDecoder.decode(text).sameElements(data) then Dice.fnv(text) else 0

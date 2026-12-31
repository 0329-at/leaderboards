package jobs

import java.nio.ByteBuffer
import java.security.MessageDigest

object Digest:
  def run(seed: Int, n: Int, rounds: Int): Int =
    val sha = MessageDigest.getInstance("SHA-256")
    var data = sha.digest(Dice(seed).bytes(n))
    for _ <- 0 until rounds do data = sha.digest(data)
    ByteBuffer.wrap(data).getInt

import java.nio.ByteBuffer
import java.security.MessageDigest

fun digest(seed: UInt, n: Int, rounds: Int): UInt {
    val sha = MessageDigest.getInstance("SHA-256")
    var data = sha.digest(Dice(seed).bytes(n))
    repeat(rounds) { data = sha.digest(data) }
    return ByteBuffer.wrap(data).int.toUInt()
}

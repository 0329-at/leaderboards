import kotlin.io.encoding.Base64

fun base64(seed: UInt, n: Int): UInt {
    val data = Dice(seed).bytes(n)
    val text = Base64.encode(data)
    return if (Base64.decode(text).contentEquals(data)) fnv(text) else 0u
}

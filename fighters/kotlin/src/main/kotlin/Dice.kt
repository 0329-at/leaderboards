class Dice(var x: UInt) {
    fun roll(): UInt {
        x = next(x)
        return x
    }

    fun word() = String(CharArray(3 + (roll() shr 30).toInt()) { 'a' + (roll() shr 24 and 15u).toInt() })

    fun bytes(n: Int) = ByteArray(n) { (roll() shr 24).toByte() }
}

fun next(x: UInt) = x * 1664525u + 1013904223u

fun fnv(data: ByteArray) = data.fold(2166136261u) { h, byte -> (h xor byte.toUByte().toUInt()) * 16777619u }

fun fnv(text: String) = fnv(text.encodeToByteArray())

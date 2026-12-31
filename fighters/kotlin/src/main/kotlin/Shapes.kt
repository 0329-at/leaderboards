abstract class Shape(var state: UInt) {
    abstract fun hit(x: UInt): UInt
}

class Adder(state: UInt) : Shape(state) {
    override fun hit(x: UInt): UInt {
        state += x
        return state shr 3
    }
}

class Scaler(state: UInt) : Shape(state) {
    override fun hit(x: UInt): UInt {
        state = (state xor x) * 31u
        return state shr 5
    }
}

class Turner(state: UInt) : Shape(state) {
    override fun hit(x: UInt): UInt {
        state = state.rotateLeft(5) + x
        return state
    }
}

class Counter(state: UInt) : Shape(state) {
    override fun hit(x: UInt) = ++state * x
}

fun shapes(seed: UInt, steps: Int): UInt {
    val dice = Dice(seed)
    val all = Array(1024) {
        val x = dice.roll()
        when (x shr 30) {
            0u -> Adder(x)
            1u -> Scaler(x)
            2u -> Turner(x)
            else -> Counter(x)
        }
    }
    var x = dice.x
    repeat(steps) { x = next(x) xor all[(x shr 12 and 1023u).toInt()].hit(x) }
    return all.fold(x) { total, shape -> total * 33u + shape.hit(1u) }
}

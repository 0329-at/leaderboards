import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.sqrt

const val SUN = 4 * PI * PI

class Body(var x: Double, var z: Double, var vy: Double, val mass: Double) {
    var y = 0.0
    var vx = 0.0
    var vz = 0.0
}

fun nbody(seed: UInt, steps: Int): UInt {
    val dice = Dice(seed)
    val bodies = Array(5) { i ->
        if (i == 0) return@Array Body(0.0, 0.0, 0.0, SUN)
        val far = 3 * i + (dice.roll() shr 24).toInt() / 256.0
        Body(far, far / 16, sqrt(SUN / far), SUN / (1000 * i))
    }
    repeat(steps) {
        for (i in bodies.indices) {
            val a = bodies[i]
            for (j in i + 1..<bodies.size) {
                val b = bodies[j]
                val x = a.x - b.x
                val y = a.y - b.y
                val z = a.z - b.z
                val near = x * x + y * y + z * z
                val pull = 0.01 / (near * sqrt(near))
                val p = b.mass * pull
                val q = a.mass * pull
                a.vx -= x * p
                a.vy -= y * p
                a.vz -= z * p
                b.vx += x * q
                b.vy += y * q
                b.vz += z * q
            }
        }
        for (b in bodies) {
            b.x += b.vx * 0.01
            b.y += b.vy * 0.01
            b.z += b.vz * 0.01
        }
    }
    var energy = 0.0
    for ((i, a) in bodies.withIndex()) {
        energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2
        for (b in bodies.drop(i + 1)) {
            val x = a.x - b.x
            val y = a.y - b.y
            val z = a.z - b.z
            energy -= a.mass * b.mass / sqrt(x * x + y * y + z * z)
        }
    }
    return (abs(energy) * 1e7 + 0.5).toUInt()
}

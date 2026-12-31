package jobs

import scala.math.{Pi, abs, sqrt}

object Nbody:
  val SUN = 4 * Pi * Pi

  final class Body(var x: Double, var z: Double, var vy: Double, val mass: Double):
    var y, vx, vz = 0.0

  def distance(x: Double, y: Double, z: Double): Double = sqrt(x * x + y * y + z * z)

  def advance(bodies: Array[Body]): Unit =
    var i = 0
    while i < bodies.length do
      val a = bodies(i)
      var j = i + 1
      while j < bodies.length do
        val b = bodies(j)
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
        j += 1
      i += 1
    for b <- bodies do
      b.x += b.vx * 0.01
      b.y += b.vy * 0.01
      b.z += b.vz * 0.01

  def energy(bodies: Array[Body]): Double =
    val moving = bodies.map(b => b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz) / 2).sum
    val pulling = bodies.combinations(2).collect:
      case Array(a, b) => a.mass * b.mass / distance(a.x - b.x, a.y - b.y, a.z - b.z)
    moving - pulling.sum

  def run(seed: Int, steps: Int): Int =
    val dice = Dice(seed)
    val planets = Array.tabulate(4): n =>
      val i = n + 1
      val far = 3 * i + (dice.roll() >>> 24) / 256.0
      Body(far, far / 16, sqrt(SUN / far), SUN / (1000 * i))
    val bodies = Body(0, 0, 0, SUN) +: planets
    for _ <- 0 until steps do advance(bodies)
    (abs(energy(bodies)) * 1e7 + 0.5).toInt

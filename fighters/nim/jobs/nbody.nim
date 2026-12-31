import std/math
import kit

type Body = object
  x, y, z, vx, vy, vz, mass: float

const Sun = 4 * PI * PI

func run*(seed, steps: uint32): uint32 =
  var dice = Dice(x: seed)
  var bodies = @[Body(mass: Sun)]
  for i in 1 .. 4:
    let far = float(3 * i) + float(dice.roll shr 24) / 256
    bodies.add Body(x: far, z: far / 16, vy: sqrt(Sun / far), mass: Sun / float(1000 * i))
  for _ in 1 .. steps:
    for i in 0 .. bodies.high:
      for j in i + 1 .. bodies.high:
        template a: untyped = bodies[i]
        template b: untyped = bodies[j]
        let
          (x, y, z) = (a.x - b.x, a.y - b.y, a.z - b.z)
          near = x * x + y * y + z * z
          pull = 0.01 / (near * sqrt(near))
          (p, q) = (b.mass * pull, a.mass * pull)
        a.vx -= x * p
        a.vy -= y * p
        a.vz -= z * p
        b.vx += x * q
        b.vy += y * q
        b.vz += z * q
    for b in bodies.mitems:
      b.x += b.vx * 0.01
      b.y += b.vy * 0.01
      b.z += b.vz * 0.01
  var energy = 0.0
  for i, a in bodies:
    energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2
    for b in bodies[i + 1 .. ^1]:
      let (x, y, z) = (a.x - b.x, a.y - b.y, a.z - b.z)
      energy -= a.mass * b.mass / sqrt(x * x + y * y + z * z)
  uint32(abs(energy) * 1e7 + 0.5)

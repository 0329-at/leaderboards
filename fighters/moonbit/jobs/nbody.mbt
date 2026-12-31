///|
priv struct Body {
  mut x : Double
  mut y : Double
  mut z : Double
  mut vx : Double
  mut vy : Double
  mut vz : Double
  mass : Double
}

///|
fn advance(bodies : FixedArray[Body]) -> Unit {
  for i, a in bodies {
    for j in (i + 1)..<bodies.length() {
      let b = bodies[j]
      let x = a.x - b.x
      let y = a.y - b.y
      let z = a.z - b.z
      let near = x * x + y * y + z * z
      let pull = 0.01 / (near * near.sqrt())
      let p = b.mass * pull
      let q = a.mass * pull
      a.vx -= x * p
      a.vy -= y * p
      a.vz -= z * p
      b.vx += x * q
      b.vy += y * q
      b.vz += z * q
    }
  }
  for b in bodies {
    b.x += b.vx * 0.01
    b.y += b.vy * 0.01
    b.z += b.vz * 0.01
  }
}

///|
fn energy(bodies : FixedArray[Body]) -> Double {
  let mut total = 0.0
  for i, a in bodies {
    total += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2
    for j in (i + 1)..<bodies.length() {
      let b = bodies[j]
      let x = a.x - b.x
      let y = a.y - b.y
      let z = a.z - b.z
      total -= a.mass * b.mass / (x * x + y * y + z * z).sqrt()
    }
  }
  total
}

///|
pub fn nbody(seed : UInt32, steps : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let sun = 4.0 * @math.PI * @math.PI
  let bodies = FixedArray::makei(5, i => {
    if i == 0 {
      Body::{ x: 0, y: 0, z: 0, vx: 0, vy: 0, vz: 0, mass: sun, }
    } else {
      let far = 3.0 * i.to_double() + (d.roll() >> 24).to_double() / 256
      let mass = sun / (1000.0 * i.to_double())
      { x: far, y: 0, z: far / 16, vx: 0, vy: (sun / far).sqrt(), vz: 0, mass, }
    }
  })
  for _ in 0U..<steps {
    advance(bodies)
  }
  (energy(bodies).abs() * 1.0e7 + 0.5).to_uint64().to_uint()
}

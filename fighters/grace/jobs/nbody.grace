use std.math
use jobs.kit.{Dice, MASK}

struct Body {
    x: f64,
    y: f64,
    z: f64,
    vx: f64,
    vy: f64,
    vz: f64,
    mass: f64,
}

pub fn run(seed: i64, steps: i64) -> i64 {
    var dice = Dice.new(seed)
    let sun = 4.0 * math.PI * math.PI
    var bodies = Vec[Body].with_capacity(5)
    bodies.push(Body { x: 0.0, y: 0.0, z: 0.0, vx: 0.0, vy: 0.0, vz: 0.0, mass: sun })
    for i in 1..5 {
        let far = (3 * i) as f64 + ((dice.roll() >> 24) as f64) / 256.0
        bodies.push(Body {
            x: far, y: 0.0, z: far / 16.0,
            vx: 0.0, vy: math.sqrt(sun / far), vz: 0.0,
            mass: sun / ((1000 * i) as f64),
        })
    }
    for _ in 0..steps {
        for i in 0..5 {
            for j in (i + 1)..5 {
                let dx = bodies[i].x - bodies[j].x
                let dy = bodies[i].y - bodies[j].y
                let dz = bodies[i].z - bodies[j].z
                let near = dx * dx + dy * dy + dz * dz
                let pull = 0.01 / (near * math.sqrt(near))
                let p = bodies[j].mass * pull
                let q = bodies[i].mass * pull
                bodies[i].vx -= dx * p
                bodies[i].vy -= dy * p
                bodies[i].vz -= dz * p
                bodies[j].vx += dx * q
                bodies[j].vy += dy * q
                bodies[j].vz += dz * q
            }
        }
        for i in 0..5 {
            bodies[i].x += bodies[i].vx * 0.01
            bodies[i].y += bodies[i].vy * 0.01
            bodies[i].z += bodies[i].vz * 0.01
        }
    }
    var energy: f64 = 0.0
    for i in 0..5 {
        let b = bodies[i]
        energy += b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz) / 2.0
    }
    for i in 0..5 {
        for j in (i + 1)..5 {
            let dx = bodies[i].x - bodies[j].x
            let dy = bodies[i].y - bodies[j].y
            let dz = bodies[i].z - bodies[j].z
            energy -= bodies[i].mass * bodies[j].mass / math.sqrt(dx * dx + dy * dy + dz * dz)
        }
    }
    ((math.fabs(energy) * 10000000.0 + 0.5) as i64) & MASK
}

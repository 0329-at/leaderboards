use super::kit::Dice;
use std::f64::consts::PI;

#[derive(Default)]
struct Body {
    x: f64,
    y: f64,
    z: f64,
    vx: f64,
    vy: f64,
    vz: f64,
    mass: f64,
}

const SUN: f64 = 4.0 * PI * PI;

pub fn run(seed: u32, steps: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut bodies = vec![Body {
        mass: SUN,
        ..Body::default()
    }];
    for i in 1..5 {
        let i = f64::from(i);
        let far = 3.0 * i + f64::from(dice.roll() >> 24) / 256.0;
        bodies.push(Body {
            x: far,
            z: far / 16.0,
            vy: (SUN / far).sqrt(),
            mass: SUN / (1000.0 * i),
            ..Body::default()
        });
    }
    for _ in 0..steps {
        for i in 0..bodies.len() {
            let (before, after) = bodies.split_at_mut(i + 1);
            let a = &mut before[i];
            for b in after {
                let (x, y, z) = (a.x - b.x, a.y - b.y, a.z - b.z);
                let near = x * x + y * y + z * z;
                let pull = 0.01 / (near * near.sqrt());
                let (p, q) = (b.mass * pull, a.mass * pull);
                a.vx -= x * p;
                a.vy -= y * p;
                a.vz -= z * p;
                b.vx += x * q;
                b.vy += y * q;
                b.vz += z * q;
            }
        }
        for b in &mut bodies {
            b.x += b.vx * 0.01;
            b.y += b.vy * 0.01;
            b.z += b.vz * 0.01;
        }
    }
    let mut energy = 0.0;
    for (i, a) in bodies.iter().enumerate() {
        energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2.0;
        for b in &bodies[i + 1..] {
            let (x, y, z) = (a.x - b.x, a.y - b.y, a.z - b.z);
            energy -= a.mass * b.mass / (x * x + y * y + z * z).sqrt();
        }
    }
    (energy.abs() * 1e7 + 0.5) as u32
}

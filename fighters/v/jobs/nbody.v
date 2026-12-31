module jobs

import math

struct Body {
	mass f64
mut:
	x  f64
	y  f64
	z  f64
	vx f64
	vy f64
	vz f64
}

fn nbody(seed u32, steps u32) u32 {
	mut d := Dice{seed}
	sun := 4 * math.pi * math.pi
	mut bodies := [Body{
		mass: sun
	}]
	for i in 1 .. 5 {
		far := 3.0 * i + f64(d.roll() >> 24) / 256
		bodies << Body{
			x:    far
			z:    far / 16
			vy:   math.sqrt(sun / far)
			mass: sun / (1000 * i)
		}
	}
	for _ in 0 .. steps {
		for i, mut a in bodies {
			for mut b in bodies[i + 1..] {
				x, y, z := a.x - b.x, a.y - b.y, a.z - b.z
				near := x * x + y * y + z * z
				pull := 0.01 / (near * math.sqrt(near))
				p, q := b.mass * pull, a.mass * pull
				a.vx -= x * p
				a.vy -= y * p
				a.vz -= z * p
				b.vx += x * q
				b.vy += y * q
				b.vz += z * q
			}
		}
		for mut b in bodies {
			b.x += b.vx * 0.01
			b.y += b.vy * 0.01
			b.z += b.vz * 0.01
		}
	}
	mut energy := 0.0
	for i, a in bodies {
		energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2
		for b in bodies[i + 1..] {
			x, y, z := a.x - b.x, a.y - b.y, a.z - b.z
			energy -= a.mass * b.mass / math.sqrt(x * x + y * y + z * z)
		}
	}
	return u32(math.abs(energy) * 1e7 + 0.5)
}

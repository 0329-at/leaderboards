package jobs

import "core:math"
import "core:math/linalg"

Body :: struct {
	at, speed: [3]f64,
	mass:      f64,
}

run_nbody :: proc(seed, steps, _: u32) -> u32 {
	d := Dice{seed}
	bodies: [5]Body
	sun := 4 * math.PI * math.PI
	bodies[0].mass = sun
	for &b, i in bodies[1:] {
		n := f64(i + 1)
		far := 3 * n + f64(roll(&d) >> 24) / 256
		b = {{far, 0, far / 16}, {0, math.sqrt(sun / far), 0}, sun / (1000 * n)}
	}
	for _ in 0 ..< steps {
		for &a, i in bodies {
			for &b in bodies[i + 1:] {
				gap := a.at - b.at
				near := linalg.dot(gap, gap)
				pull := 0.01 / (near * math.sqrt(near))
				a.speed -= gap * (b.mass * pull)
				b.speed += gap * (a.mass * pull)
			}
		}
		for &b in bodies {
			b.at += b.speed * 0.01
		}
	}
	energy: f64
	for a, i in bodies {
		energy += a.mass * linalg.dot(a.speed, a.speed) / 2
		for b in bodies[i + 1:] {
			energy -= a.mass * b.mass / linalg.distance(a.at, b.at)
		}
	}
	return u32(abs(energy) * 1e7 + 0.5)
}

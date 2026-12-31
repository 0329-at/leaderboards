package jobs

import "math"

type body struct{ x, y, z, vx, vy, vz, mass float64 }

func nbody(seed, steps uint32) uint32 {
	d := dice{seed}
	sun := 4 * math.Pi * math.Pi
	bodies := []body{{mass: sun}}
	for i := 1.0; i < 5; i++ {
		far := 3*i + float64(d.roll()>>24)/256
		bodies = append(bodies, body{x: far, z: far / 16, vy: math.Sqrt(sun / far), mass: sun / (1000 * i)})
	}
	for range steps {
		for i := range bodies {
			a := &bodies[i]
			for j := i + 1; j < len(bodies); j++ {
				b := &bodies[j]
				x, y, z := a.x-b.x, a.y-b.y, a.z-b.z
				near := x*x + y*y + z*z
				pull := 0.01 / (near * math.Sqrt(near))
				p, q := b.mass*pull, a.mass*pull
				a.vx -= x * p
				a.vy -= y * p
				a.vz -= z * p
				b.vx += x * q
				b.vy += y * q
				b.vz += z * q
			}
		}
		for i := range bodies {
			b := &bodies[i]
			b.x += b.vx * 0.01
			b.y += b.vy * 0.01
			b.z += b.vz * 0.01
		}
	}
	energy := 0.0
	for i, a := range bodies {
		energy += a.mass * (a.vx*a.vx + a.vy*a.vy + a.vz*a.vz) / 2
		for _, b := range bodies[i+1:] {
			x, y, z := a.x-b.x, a.y-b.y, a.z-b.z
			energy -= a.mass * b.mass / math.Sqrt(x*x+y*y+z*z)
		}
	}
	return uint32(math.Abs(energy)*1e7 + 0.5)
}

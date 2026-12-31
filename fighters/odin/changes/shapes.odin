package jobs

import "core:math/bits"

Adder :: distinct u32
Scaler :: distinct u32
Turner :: distinct u32
Counter :: distinct u32
Mixer :: distinct u32

Shape :: union #no_nil {
	Adder,
	Scaler,
	Turner,
	Counter,
	Mixer,
}

make_shape :: proc(x: u32) -> Shape {
	switch x % 5 {
	case 0:
		return Adder(x)
	case 1:
		return Scaler(x)
	case 2:
		return Turner(x)
	case 3:
		return Counter(x)
	case:
		return Mixer(x)
	}
}

hit :: proc(shape: ^Shape, x: u32) -> u32 {
	switch &s in shape {
	case Adder:
		s += Adder(x)
		return u32(s) >> 3
	case Scaler:
		s = (s ~ Scaler(x)) * 31
		return u32(s) >> 5
	case Turner:
		s = Turner(bits.rotate_left32(u32(s), 5) + x)
		return u32(s)
	case Counter:
		s += 1
		return u32(s) * x
	case Mixer:
		s = (s + Mixer(x)) ~ s >> 7
		return u32(s) >> 1
	}
	unreachable()
}

run_shapes :: proc(seed, steps, _: u32) -> u32 {
	d := Dice{seed}
	shapes: [1024]Shape
	for &shape in shapes {
		shape = make_shape(roll(&d))
	}
	x := d.x
	for _ in 0 ..< steps {
		x = next(x) ~ hit(&shapes[x >> 12 & 1023], x)
	}
	for &shape in shapes {
		x = x * 33 + hit(&shape, 1)
	}
	return x
}

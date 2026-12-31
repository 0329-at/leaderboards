module jobs

interface Shape {
mut:
	hit(x u32) u32
}

struct Adder {
mut:
	state u32
}

fn (mut s Adder) hit(x u32) u32 {
	s.state += x
	return s.state >> 3
}

struct Scaler {
mut:
	state u32
}

fn (mut s Scaler) hit(x u32) u32 {
	s.state = (s.state ^ x) * 31
	return s.state >> 5
}

struct Turner {
mut:
	state u32
}

fn (mut s Turner) hit(x u32) u32 {
	s.state = (s.state << 5 | s.state >> 27) + x
	return s.state
}

struct Counter {
mut:
	state u32
}

fn (mut s Counter) hit(x u32) u32 {
	s.state++
	return s.state * x
}

struct Mixer {
mut:
	state u32
}

fn (mut s Mixer) hit(x u32) u32 {
	s.state = (s.state + x) ^ (s.state >> 7)
	return s.state >> 1
}

fn new_shape(x u32) Shape {
	return match x % 5 {
		0 { Shape(Adder{x}) }
		1 { Scaler{x} }
		2 { Turner{x} }
		3 { Counter{x} }
		else { Mixer{x} }
	}
}

fn shapes(seed u32, steps u32) u32 {
	mut d := Dice{seed}
	mut all := []Shape{len: 1024, init: new_shape(d.roll())}
	mut x := d.x
	for _ in 0 .. steps {
		x = next(x) ^ all[x >> 12 & 1023].hit(x)
	}
	for mut s in all {
		x = x * 33 + s.hit(1)
	}
	return x
}

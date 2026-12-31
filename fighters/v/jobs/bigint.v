module jobs

import math.big

fn (mut d Dice) product(n u32) big.Integer {
	mut value := big.one_int
	for _ in 0 .. n {
		value *= big.integer_from_u32(d.roll() | 1)
	}
	return value
}

fn bigint(seed u32, n u32, rounds u32) u32 {
	mut d := Dice{seed}
	mut total := u32(0)
	for _ in 0 .. rounds {
		a, b := d.product(n), d.product(n)
		total = total * 31 + fnv((a * (b + big.one_int)).str())
	}
	return total
}

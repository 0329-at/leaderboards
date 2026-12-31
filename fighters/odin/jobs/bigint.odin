package jobs

import "core:math/big"

product :: proc(d: ^Dice, n: u32, out: ^big.Int) {
	big.set(out, 1)
	by: big.Int
	defer big.destroy(&by)
	for _ in 0 ..< n {
		big.set(&by, roll(d) | 1)
		big.mul(out, out, &by)
	}
}

run_bigint :: proc(seed, n, rounds: u32) -> (total: u32) {
	d := Dice{seed}
	a, b: big.Int
	defer big.destroy(&a, &b)
	for _ in 0 ..< rounds {
		product(&d, n, &a)
		product(&d, n, &b)
		big.add(&b, &b, 1)
		big.mul(&a, &a, &b)
		text, err := big.itoa(&a)
		assert(err == nil)
		defer delete(text)
		total = total * 31 + fnv(text)
	}
	return
}

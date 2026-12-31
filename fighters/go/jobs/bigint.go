package jobs

import "math/big"

func product(d *dice, n uint32) *big.Int {
	value := big.NewInt(1)
	for range n {
		value.Mul(value, big.NewInt(int64(d.roll()|1)))
	}
	return value
}

func bigint(seed, n, rounds uint32) uint32 {
	d := dice{seed}
	var total uint32
	for range rounds {
		a, b := product(&d, n), product(&d, n)
		b.Add(b, big.NewInt(1))
		total = total*31 + fnv(a.Mul(a, b).String())
	}
	return total
}

package jobs

import "core:crypto/hash"
import "core:encoding/endian"

run_digest :: proc(seed, n, rounds: u32) -> u32 {
	d := Dice{seed}
	data := make([]u8, n)
	defer delete(data)
	for &byte in data {
		byte = u8(roll(&d) >> 24)
	}
	sum: [32]u8
	hash.hash(.SHA256, data, sum[:])
	for _ in 0 ..< rounds {
		hash.hash(.SHA256, sum[:], sum[:])
	}
	return endian.unchecked_get_u32be(sum[:])
}

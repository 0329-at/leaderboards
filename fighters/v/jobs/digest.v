module jobs

import crypto.sha256
import encoding.binary

fn digest(seed u32, n u32, rounds u32) u32 {
	mut d := Dice{seed}
	mut hash := sha256.sum([]u8{len: int(n), init: u8(d.roll() >> 24)})
	for _ in 0 .. rounds {
		hash = sha256.sum(hash)
	}
	return binary.big_endian_u32(hash)
}

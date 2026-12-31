module jobs

import encoding.base64

fn base64s(seed u32, n u32) u32 {
	mut d := Dice{seed}
	data := []u8{len: int(n), init: u8(d.roll() >> 24)}
	text := base64.encode(data)
	return if base64.decode(text) == data { fnv(text) } else { 0 }
}

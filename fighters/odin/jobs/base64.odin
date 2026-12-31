package jobs

import "core:encoding/base64"
import "core:slice"

run_base64 :: proc(seed, n, _: u32) -> u32 {
	d := Dice{seed}
	data := make([]u8, n)
	defer delete(data)
	for &byte in data {
		byte = u8(roll(&d) >> 24)
	}
	text := base64.encode(data)
	defer delete(text)
	back, err := base64.decode(text)
	defer delete(back)
	return fnv(text) if err == nil && slice.equal(back, data) else 0
}

module jobs

import arrays

struct Record {
	key u32
	id  u32
}

fn sorts(seed u32, n u32) u32 {
	mut d := Dice{seed}
	mut records := []Record{len: int(n), init: Record{d.roll() >> 20, u32(index)}}
	arrays.stable_sort(mut records, |a, b| a.key < b.key || (a.key == b.key && a.id > b.id))
	mut total := u32(0)
	for r in records {
		total = total * 31 + (r.id ^ r.key)
	}
	return total
}

package jobs

import "core:slice"

Record :: struct {
	key, id: u32,
}

run_sort :: proc(seed, n, _: u32) -> (total: u32) {
	d := Dice{seed}
	records := make([]Record, n)
	defer delete(records)
	for &r, id in records {
		r = {roll(&d) >> 20, u32(id)}
	}
	slice.stable_sort_by(records, proc(a, b: Record) -> bool {
		return a.key < b.key || a.key == b.key && a.id > b.id
	})
	for r in records {
		total = total * 31 + (r.id ~ r.key)
	}
	return
}

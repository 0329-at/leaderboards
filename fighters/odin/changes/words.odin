package jobs

import "core:slice"

run_words :: proc(seed, n, _: u32) -> (total: u32) {
	d := Dice{seed}
	counts: map[string]u32
	defer delete(counts)
	for _ in 0 ..< n {
		counts[word(&d)] += 1
	}
	ranked, _ := slice.map_entries(counts)
	defer delete(ranked)
	slice.sort_by(ranked, proc(a, b: slice.Map_Entry(string, u32)) -> bool {
		return a.value > b.value || a.value == b.value && a.key < b.key
	})
	for entry in ranked[:min(10, len(ranked))] {
		total = total * 31 + fnv(entry.key) + entry.value
	}
	return
}

module jobs

import maps

struct Tally {
	word  string
	count u32
}

fn (a Tally) < (b Tally) bool {
	return a.count > b.count || (a.count == b.count && a.word < b.word)
}

fn words(seed u32, n u32) u32 {
	mut d := Dice{seed}
	mut counts := map[string]u32{}
	for _ in 0 .. n {
		counts[d.word()]++
	}
	mut total := u32(0)
	mut ranked := maps.to_array(counts, |word, count| Tally{word, count})
	ranked.sort()
	for r in ranked#[..10] {
		total = total * 31 + fnv(r.word) + r.count
	}
	return total
}

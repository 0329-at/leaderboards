package jobs

run_words :: proc(seed, n, _: u32) -> (total: u32) {
	d := Dice{seed}
	counts: map[string]u32
	defer delete(counts)
	for _ in 0 ..< n {
		counts[word(&d)] += 1
	}
	for text, count in counts {
		total += fnv(text) * count * count
	}
	return total ~ u32(len(counts))
}

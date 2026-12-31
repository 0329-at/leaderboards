module jobs

fn words(seed u32, n u32) u32 {
	mut d := Dice{seed}
	mut counts := map[string]u32{}
	for _ in 0 .. n {
		counts[d.word()]++
	}
	mut total := u32(0)
	for word, count in counts {
		total += fnv(word) * count * count
	}
	return total ^ u32(counts.len)
}

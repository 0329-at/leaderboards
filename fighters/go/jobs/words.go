package jobs

func words(seed, n uint32) uint32 {
	d := dice{seed}
	counts := map[string]uint32{}
	for range n {
		counts[d.word()]++
	}
	var total uint32
	for word, count := range counts {
		total += fnv(word) * count * count
	}
	return total ^ uint32(len(counts))
}

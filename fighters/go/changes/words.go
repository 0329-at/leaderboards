package jobs

import (
	"cmp"
	"maps"
	"slices"
)

func words(seed, n uint32) uint32 {
	d := dice{seed}
	counts := map[string]uint32{}
	for range n {
		counts[d.word()]++
	}
	ranked := slices.SortedFunc(maps.Keys(counts), func(a, b string) int {
		return cmp.Or(cmp.Compare(counts[b], counts[a]), cmp.Compare(a, b))
	})
	var total uint32
	for _, word := range ranked[:min(10, len(ranked))] {
		total = total*31 + fnv(word) + counts[word]
	}
	return total
}

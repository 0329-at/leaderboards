package jobs

import (
	"cmp"
	"slices"
)

type record struct{ key, id uint32 }

func sorts(seed, n uint32) uint32 {
	d := dice{seed}
	records := make([]record, n)
	for i := range records {
		records[i] = record{d.roll() >> 20, uint32(i)}
	}
	slices.SortFunc(records, func(a, b record) int {
		return cmp.Or(cmp.Compare(a.key, b.key), cmp.Compare(b.id, a.id))
	})
	var total uint32
	for _, r := range records {
		total = total*31 + (r.id ^ r.key)
	}
	return total
}

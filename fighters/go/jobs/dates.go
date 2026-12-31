package jobs

import (
	"fmt"
	"time"
)

func dates(seed, n uint32) uint32 {
	d := dice{seed}
	var total uint32
	for range n {
		day := time.Unix(int64(d.roll()%40000)*86400, 0).UTC()
		text := day.Format(time.DateOnly)
		if back, err := time.Parse(time.DateOnly, text); err != nil || !back.Equal(day) {
			return 0
		}
		total = total*31 + fnv(fmt.Sprintf("%s %d", text, (day.Weekday()+6)%7+1))
	}
	return total
}

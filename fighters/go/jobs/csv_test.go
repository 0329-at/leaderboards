package jobs

import "testing"

func TestCsv(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 20, 0x1ab336bb},
		{9, 20, 0x0bbafe57},
		{2026, 20, 0x17b9509d},
	} {
		if got := csvs(c.seed, c.a); got != c.want {
			t.Errorf("csv(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

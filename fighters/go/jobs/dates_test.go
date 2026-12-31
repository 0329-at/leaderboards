package jobs

import "testing"

func TestDates(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 20, 0xcf77366d},
		{9, 20, 0x10e41e19},
		{2026, 20, 0x02a64521},
	} {
		if got := dates(c.seed, c.a); got != c.want {
			t.Errorf("dates(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

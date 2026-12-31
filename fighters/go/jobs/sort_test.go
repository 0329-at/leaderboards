package jobs

import "testing"

func TestSort(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 100, 0x4469fb69},
		{9, 100, 0xf1ab87d8},
		{2026, 100, 0xd0eca2f6},
	} {
		if got := sorts(c.seed, c.a); got != c.want {
			t.Errorf("sort(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

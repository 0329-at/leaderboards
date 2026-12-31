package jobs

import "testing"

func TestTrees(t *testing.T) {
	for _, c := range []struct{ seed, a, b, want uint32 }{
		{1, 4, 2, 0x1675ebf7},
		{9, 4, 2, 0x176ad8af},
		{2026, 4, 2, 0xa72148fc},
	} {
		if got := trees(c.seed, c.a, c.b); got != c.want {
			t.Errorf("trees(%d, %d, %d) = %#x, want %#x", c.seed, c.a, c.b, got, c.want)
		}
	}
}

package jobs

import "testing"

func TestMatrix(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 8, 0x1937b450},
		{9, 8, 0x3716b440},
		{2026, 8, 0x26c7cb53},
	} {
		if got := matrix(c.seed, c.a); got != c.want {
			t.Errorf("matrix(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

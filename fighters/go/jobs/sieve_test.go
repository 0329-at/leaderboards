package jobs

import "testing"

func TestSieve(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 1000, 0x0e64703d},
		{9, 1000, 0xbe299b54},
		{2026, 1000, 0x6be20e43},
	} {
		if got := sieve(c.seed, c.a); got != c.want {
			t.Errorf("sieve(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

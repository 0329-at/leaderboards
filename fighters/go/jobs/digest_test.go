package jobs

import "testing"

func TestDigest(t *testing.T) {
	for _, c := range []struct{ seed, a, b, want uint32 }{
		{1, 100, 3, 0x096af1d8},
		{9, 100, 3, 0x26031f4c},
		{2026, 100, 3, 0xe3742221},
	} {
		if got := digest(c.seed, c.a, c.b); got != c.want {
			t.Errorf("digest(%d, %d, %d) = %#x, want %#x", c.seed, c.a, c.b, got, c.want)
		}
	}
}

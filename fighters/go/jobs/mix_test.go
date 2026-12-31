package jobs

import "testing"

func TestMix(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 50, 0x18d7f22c},
		{9, 50, 0xa3033a3c},
		{2026, 50, 0x8ba33c0d},
	} {
		if got := mix(c.seed, c.a); got != c.want {
			t.Errorf("mix(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

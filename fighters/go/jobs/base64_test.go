package jobs

import "testing"

func TestBase64(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 100, 0x591991d7},
		{9, 100, 0xf282c169},
		{2026, 100, 0x0cf7e580},
	} {
		if got := base64s(c.seed, c.a); got != c.want {
			t.Errorf("base64(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

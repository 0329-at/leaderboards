package jobs

import "testing"

func TestSqueeze(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 200, 0x49bb9b88},
		{9, 200, 0x5bc7375a},
		{2026, 200, 0x42df79ba},
	} {
		if got := squeeze(c.seed, c.a); got != c.want {
			t.Errorf("squeeze(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

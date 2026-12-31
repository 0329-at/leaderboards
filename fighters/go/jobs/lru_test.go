package jobs

import "testing"

func TestLru(t *testing.T) {
	for _, c := range []struct{ seed, a, b, want uint32 }{
		{1, 10, 200, 0xf352ff62},
		{9, 10, 200, 0x8b90ff8e},
		{2026, 10, 200, 0x72c6d165},
	} {
		if got := lru(c.seed, c.a, c.b); got != c.want {
			t.Errorf("lru(%d, %d, %d) = %#x, want %#x", c.seed, c.a, c.b, got, c.want)
		}
	}
}

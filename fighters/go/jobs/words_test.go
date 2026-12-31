package jobs

import "testing"

func TestWords(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 100, 0x2cf3dbba},
		{9, 100, 0xb3284208},
		{2026, 100, 0xd96834a6},
	} {
		if got := words(c.seed, c.a); got != c.want {
			t.Errorf("words(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

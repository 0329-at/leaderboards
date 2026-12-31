package jobs

import "testing"

func TestLife(t *testing.T) {
	for _, c := range []struct{ seed, a, b, want uint32 }{
		{1, 16, 4, 0x63ecb126},
		{9, 16, 4, 0x0d6b5feb},
		{2026, 16, 4, 0xcf00c721},
	} {
		if got := life(c.seed, c.a, c.b); got != c.want {
			t.Errorf("life(%d, %d, %d) = %#x, want %#x", c.seed, c.a, c.b, got, c.want)
		}
	}
}

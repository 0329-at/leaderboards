package jobs

import "testing"

func TestShapes(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 2000, 0xe1c9c808},
		{9, 2000, 0xf7de4a34},
		{2026, 2000, 0x76c67dff},
	} {
		if got := shapes(c.seed, c.a); got != c.want {
			t.Errorf("shapes(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

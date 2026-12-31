package jobs

import "testing"

func TestRoute(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 50, 0x0121baa8},
		{9, 50, 0x40d3c8e8},
		{2026, 50, 0x5f766293},
	} {
		if got := route(c.seed, c.a); got != c.want {
			t.Errorf("route(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

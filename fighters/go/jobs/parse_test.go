package jobs

import "testing"

func TestParse(t *testing.T) {
	for _, c := range []struct{ seed, a, b, want uint32 }{
		{1, 50, 2, 0x918887bd},
		{9, 50, 2, 0x2f8d9551},
		{2026, 50, 2, 0x8cbe556f},
	} {
		if got := parse(c.seed, c.a, c.b); got != c.want {
			t.Errorf("parse(%d, %d, %d) = %#x, want %#x", c.seed, c.a, c.b, got, c.want)
		}
	}
}

package jobs

import "testing"

func TestRegex(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 50, 0x87205c18},
		{9, 50, 0x6b5d1a4e},
		{2026, 50, 0x09eb6b7f},
	} {
		if got := regex(c.seed, c.a); got != c.want {
			t.Errorf("regex(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

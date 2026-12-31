package jobs

import "testing"

func TestBigint(t *testing.T) {
	for _, c := range []struct{ seed, a, b, want uint32 }{
		{1, 5, 2, 0xb8b10f3d},
		{9, 5, 2, 0x0821646c},
		{2026, 5, 2, 0x9079bbb2},
	} {
		if got := bigint(c.seed, c.a, c.b); got != c.want {
			t.Errorf("bigint(%d, %d, %d) = %#x, want %#x", c.seed, c.a, c.b, got, c.want)
		}
	}
}

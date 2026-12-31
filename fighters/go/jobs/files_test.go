package jobs

import "testing"

func TestFiles(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 20, 0x8540c784},
		{9, 20, 0x49280aa7},
		{2026, 20, 0xf8275eee},
	} {
		if got := files(c.seed, c.a); got != c.want {
			t.Errorf("files(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

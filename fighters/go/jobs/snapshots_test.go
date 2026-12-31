package jobs

import "testing"

func TestSnapshots(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 50, 0xe171b969},
		{9, 50, 0x099ec980},
		{2026, 50, 0x1c7081bd},
	} {
		if got := snapshots(c.seed, c.a); got != c.want {
			t.Errorf("snapshots(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

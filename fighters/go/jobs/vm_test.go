package jobs

import "testing"

func TestVm(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 50, 0xdda98940},
		{9, 50, 0x7d1037e7},
		{2026, 50, 0x65ab6881},
	} {
		if got := vm(c.seed, c.a); got != c.want {
			t.Errorf("vm(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

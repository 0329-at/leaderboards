package jobs

import "testing"

func TestNbody(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 10, 0x00347cb1},
		{9, 10, 0x0034cda5},
		{2026, 10, 0x0037d10c},
	} {
		got := nbody(c.seed, c.a)
		if off := int32(got - c.want); off < -1 || off > 1 {
			t.Errorf("nbody(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

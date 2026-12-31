package jobs

import "testing"

func TestMarkdown(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 40, 0xadd0e289},
		{9, 40, 0xcea4829b},
		{2026, 40, 0x2030048c},
	} {
		if got := markdown(c.seed, c.a); got != c.want {
			t.Errorf("markdown(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

package jobs

import "testing"

func TestJson(t *testing.T) {
	for _, c := range []struct{ seed, a, want uint32 }{
		{1, 20, 0xf791ede3},
		{9, 20, 0x3b2fa895},
		{2026, 20, 0x23ed4cba},
	} {
		if got := jsons(c.seed, c.a); got != c.want {
			t.Errorf("json(%d, %d) = %#x, want %#x", c.seed, c.a, got, c.want)
		}
	}
}

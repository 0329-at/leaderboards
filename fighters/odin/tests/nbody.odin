package tests

import "core:testing"

import "../jobs"

// The last digit may differ between processors.
near :: proc(got, want: u32) -> bool {
	return max(got, want) - min(got, want) <= 1
}

@(test)
nbody :: proc(t: ^testing.T) {
	testing.expect(t, near(jobs.run_nbody(1, 10, 0), 0x00347cb1))
	testing.expect(t, near(jobs.run_nbody(9, 10, 0), 0x0034cda5))
	testing.expect(t, near(jobs.run_nbody(2026, 10, 0), 0x0037d10c))
}

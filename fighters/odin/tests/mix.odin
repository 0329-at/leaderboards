package tests

import "core:testing"

import "../jobs"

@(test)
mix :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_mix(1, 50, 0), 0x18d7f22c)
	testing.expect_value(t, jobs.run_mix(9, 50, 0), 0xa3033a3c)
	testing.expect_value(t, jobs.run_mix(2026, 50, 0), 0x8ba33c0d)
}

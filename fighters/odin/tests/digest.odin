package tests

import "core:testing"

import "../jobs"

@(test)
digest :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_digest(1, 100, 3), 0x096af1d8)
	testing.expect_value(t, jobs.run_digest(9, 100, 3), 0x26031f4c)
	testing.expect_value(t, jobs.run_digest(2026, 100, 3), 0xe3742221)
}

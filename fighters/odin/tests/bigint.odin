package tests

import "core:testing"

import "../jobs"

@(test)
bigint :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_bigint(1, 5, 2), 0xb8b10f3d)
	testing.expect_value(t, jobs.run_bigint(9, 5, 2), 0x0821646c)
	testing.expect_value(t, jobs.run_bigint(2026, 5, 2), 0x9079bbb2)
}

package tests

import "core:testing"

import "../jobs"

@(test)
matrix_ :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_matrix(1, 8, 0), 0x1937b450)
	testing.expect_value(t, jobs.run_matrix(9, 8, 0), 0x3716b440)
	testing.expect_value(t, jobs.run_matrix(2026, 8, 0), 0x26c7cb53)
}

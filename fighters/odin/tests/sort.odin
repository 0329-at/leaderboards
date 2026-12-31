package tests

import "core:testing"

import "../jobs"

@(test)
sort :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_sort(1, 100, 0), 0x4469fb69)
	testing.expect_value(t, jobs.run_sort(9, 100, 0), 0xf1ab87d8)
	testing.expect_value(t, jobs.run_sort(2026, 100, 0), 0xd0eca2f6)
}

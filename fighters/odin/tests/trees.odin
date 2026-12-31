package tests

import "core:testing"

import "../jobs"

@(test)
trees :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_trees(1, 4, 2), 0x1675ebf7)
	testing.expect_value(t, jobs.run_trees(9, 4, 2), 0x176ad8af)
	testing.expect_value(t, jobs.run_trees(2026, 4, 2), 0xa72148fc)
}

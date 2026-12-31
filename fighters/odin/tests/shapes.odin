package tests

import "core:testing"

import "../jobs"

@(test)
shapes :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_shapes(1, 2000, 0), 0xe1c9c808)
	testing.expect_value(t, jobs.run_shapes(9, 2000, 0), 0xf7de4a34)
	testing.expect_value(t, jobs.run_shapes(2026, 2000, 0), 0x76c67dff)
}

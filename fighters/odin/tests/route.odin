package tests

import "core:testing"

import "../jobs"

@(test)
route :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_route(1, 50, 0), 0x0121baa8)
	testing.expect_value(t, jobs.run_route(9, 50, 0), 0x40d3c8e8)
	testing.expect_value(t, jobs.run_route(2026, 50, 0), 0x5f766293)
}

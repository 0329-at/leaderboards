package tests

import "core:testing"

import "../jobs"

@(test)
life :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_life(1, 16, 4), 0x63ecb126)
	testing.expect_value(t, jobs.run_life(9, 16, 4), 0x0d6b5feb)
	testing.expect_value(t, jobs.run_life(2026, 16, 4), 0xcf00c721)
}

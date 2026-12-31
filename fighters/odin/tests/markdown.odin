package tests

import "core:testing"

import "../jobs"

@(test)
markdown :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_markdown(1, 40, 0), 0xadd0e289)
	testing.expect_value(t, jobs.run_markdown(9, 40, 0), 0xcea4829b)
	testing.expect_value(t, jobs.run_markdown(2026, 40, 0), 0x2030048c)
}

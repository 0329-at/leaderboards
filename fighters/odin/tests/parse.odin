package tests

import "core:testing"

import "../jobs"

@(test)
parse :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_parse(1, 50, 2), 0x918887bd)
	testing.expect_value(t, jobs.run_parse(9, 50, 2), 0x2f8d9551)
	testing.expect_value(t, jobs.run_parse(2026, 50, 2), 0x8cbe556f)
}

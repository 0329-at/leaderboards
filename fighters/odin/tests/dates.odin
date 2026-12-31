package tests

import "core:testing"

import "../jobs"

@(test)
dates :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_dates(1, 20, 0), 0xcf77366d)
	testing.expect_value(t, jobs.run_dates(9, 20, 0), 0x10e41e19)
	testing.expect_value(t, jobs.run_dates(2026, 20, 0), 0x02a64521)
}

package tests

import "core:testing"

import "../jobs"

@(test)
regex :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_regex(1, 50, 0), 0x87205c18)
	testing.expect_value(t, jobs.run_regex(9, 50, 0), 0x6b5d1a4e)
	testing.expect_value(t, jobs.run_regex(2026, 50, 0), 0x09eb6b7f)
}

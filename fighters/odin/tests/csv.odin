package tests

import "core:testing"

import "../jobs"

@(test)
csv :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_csv(1, 20, 0), 0x1ab336bb)
	testing.expect_value(t, jobs.run_csv(9, 20, 0), 0x0bbafe57)
	testing.expect_value(t, jobs.run_csv(2026, 20, 0), 0x17b9509d)
}

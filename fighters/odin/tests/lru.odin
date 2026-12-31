package tests

import "core:testing"

import "../jobs"

@(test)
lru :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_lru(1, 10, 200), 0xf352ff62)
	testing.expect_value(t, jobs.run_lru(9, 10, 200), 0x8b90ff8e)
	testing.expect_value(t, jobs.run_lru(2026, 10, 200), 0x72c6d165)
}

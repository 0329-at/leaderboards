package tests

import "core:testing"

import "../jobs"

@(test)
squeeze :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_squeeze(1, 200, 0), 0x49bb9b88)
	testing.expect_value(t, jobs.run_squeeze(9, 200, 0), 0x5bc7375a)
	testing.expect_value(t, jobs.run_squeeze(2026, 200, 0), 0x42df79ba)
}

package tests

import "core:testing"

import "../jobs"

@(test)
base64 :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_base64(1, 100, 0), 0x591991d7)
	testing.expect_value(t, jobs.run_base64(9, 100, 0), 0xf282c169)
	testing.expect_value(t, jobs.run_base64(2026, 100, 0), 0x0cf7e580)
}

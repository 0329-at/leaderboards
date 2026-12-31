package tests

import "core:testing"

import "../jobs"

@(test)
json :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_json(1, 20, 0), 0xf791ede3)
	testing.expect_value(t, jobs.run_json(9, 20, 0), 0x3b2fa895)
	testing.expect_value(t, jobs.run_json(2026, 20, 0), 0x23ed4cba)
}

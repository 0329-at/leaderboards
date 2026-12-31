package tests

import "core:testing"

import "../jobs"

@(test)
snapshots :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_snapshots(1, 50, 0), 0xe171b969)
	testing.expect_value(t, jobs.run_snapshots(9, 50, 0), 0x099ec980)
	testing.expect_value(t, jobs.run_snapshots(2026, 50, 0), 0x1c7081bd)
}

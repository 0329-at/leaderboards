package tests

import "core:testing"

import "../jobs"

@(test)
files :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_files(1, 20, 0), 0x8540c784)
	testing.expect_value(t, jobs.run_files(9, 20, 0), 0x49280aa7)
	testing.expect_value(t, jobs.run_files(2026, 20, 0), 0xf8275eee)
}

package tests

import "core:testing"

import "../jobs"

@(test)
sieve :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_sieve(1, 1000, 0), 0x0e64703d)
	testing.expect_value(t, jobs.run_sieve(9, 1000, 0), 0xbe299b54)
	testing.expect_value(t, jobs.run_sieve(2026, 1000, 0), 0x6be20e43)
}

package tests

import "core:testing"

import "../jobs"

@(test)
words :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_words(1, 100, 0), 0x2cf3dbba)
	testing.expect_value(t, jobs.run_words(9, 100, 0), 0xb3284208)
	testing.expect_value(t, jobs.run_words(2026, 100, 0), 0xd96834a6)
}

package tests

import "core:testing"

import "../jobs"

@(test)
vm :: proc(t: ^testing.T) {
	testing.expect_value(t, jobs.run_vm(1, 50, 0), 0xdda98940)
	testing.expect_value(t, jobs.run_vm(9, 50, 0), 0x7d1037e7)
	testing.expect_value(t, jobs.run_vm(2026, 50, 0), 0x65ab6881)
}

///|
test "snapshots" {
  assert_eq(@jobs.snapshots(1, 50), 0xe171b969)
  assert_eq(@jobs.snapshots(9, 50), 0x099ec980)
  assert_eq(@jobs.snapshots(2026, 50), 0x1c7081bd)
}

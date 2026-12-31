///|
test "parse" {
  assert_eq(@jobs.parse(1, 50, 2), 0x918887bd)
  assert_eq(@jobs.parse(9, 50, 2), 0x2f8d9551)
  assert_eq(@jobs.parse(2026, 50, 2), 0x8cbe556f)
}

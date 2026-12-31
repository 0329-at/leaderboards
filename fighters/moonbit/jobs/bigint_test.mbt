///|
test "bigint" {
  assert_eq(@jobs.bigint(1, 5, 2), 0xb8b10f3d)
  assert_eq(@jobs.bigint(9, 5, 2), 0x0821646c)
  assert_eq(@jobs.bigint(2026, 5, 2), 0x9079bbb2)
}

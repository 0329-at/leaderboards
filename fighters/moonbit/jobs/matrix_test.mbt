///|
test "matrix" {
  assert_eq(@jobs.matrix(1, 8), 0x1937b450)
  assert_eq(@jobs.matrix(9, 8), 0x3716b440)
  assert_eq(@jobs.matrix(2026, 8), 0x26c7cb53)
}

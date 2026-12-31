///|
test "digest" {
  assert_eq(@jobs.digest(1, 100, 3), 0x096af1d8)
  assert_eq(@jobs.digest(9, 100, 3), 0x26031f4c)
  assert_eq(@jobs.digest(2026, 100, 3), 0xe3742221)
}

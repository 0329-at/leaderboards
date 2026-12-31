///|
test "mix" {
  assert_eq(@jobs.mix(1, 50), 0x18d7f22c)
  assert_eq(@jobs.mix(9, 50), 0xa3033a3c)
  assert_eq(@jobs.mix(2026, 50), 0x8ba33c0d)
}

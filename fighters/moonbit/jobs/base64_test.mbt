///|
test "base64" {
  assert_eq(@jobs.base64(1, 100), 0x591991d7)
  assert_eq(@jobs.base64(9, 100), 0xf282c169)
  assert_eq(@jobs.base64(2026, 100), 0x0cf7e580)
}

///|
test "squeeze" {
  assert_eq(@jobs.squeeze(1, 200), 0x49bb9b88)
  assert_eq(@jobs.squeeze(9, 200), 0x5bc7375a)
  assert_eq(@jobs.squeeze(2026, 200), 0x42df79ba)
}

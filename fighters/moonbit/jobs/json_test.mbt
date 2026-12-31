///|
test "json" {
  assert_eq(@jobs.json(1, 20), 0xf791ede3)
  assert_eq(@jobs.json(9, 20), 0x3b2fa895)
  assert_eq(@jobs.json(2026, 20), 0x23ed4cba)
}

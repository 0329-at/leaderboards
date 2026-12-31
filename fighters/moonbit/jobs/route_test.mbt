///|
test "route" {
  assert_eq(@jobs.route(1, 50), 0x0121baa8)
  assert_eq(@jobs.route(9, 50), 0x40d3c8e8)
  assert_eq(@jobs.route(2026, 50), 0x5f766293)
}

///|
test "nbody" {
  assert_eq(@jobs.nbody(1, 10), 0x00347cb1)
  assert_eq(@jobs.nbody(9, 10), 0x0034cda5)
  assert_eq(@jobs.nbody(2026, 10), 0x0037d10c)
}

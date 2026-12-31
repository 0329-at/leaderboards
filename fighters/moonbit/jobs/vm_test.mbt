///|
test "vm" {
  assert_eq(@jobs.vm(1, 50), 0xdda98940)
  assert_eq(@jobs.vm(9, 50), 0x7d1037e7)
  assert_eq(@jobs.vm(2026, 50), 0x65ab6881)
}

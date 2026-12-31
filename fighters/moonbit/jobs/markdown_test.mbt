///|
test "markdown" {
  assert_eq(@jobs.markdown(1, 40), 0xadd0e289)
  assert_eq(@jobs.markdown(9, 40), 0xcea4829b)
  assert_eq(@jobs.markdown(2026, 40), 0x2030048c)
}

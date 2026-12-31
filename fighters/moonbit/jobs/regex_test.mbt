///|
test "regex" {
  assert_eq(@jobs.regex(1, 50), 0x87205c18)
  assert_eq(@jobs.regex(9, 50), 0x6b5d1a4e)
  assert_eq(@jobs.regex(2026, 50), 0x09eb6b7f)
}

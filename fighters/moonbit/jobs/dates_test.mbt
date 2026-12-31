///|
test "dates" {
  assert_eq(@jobs.dates(1, 20), 0xcf77366d)
  assert_eq(@jobs.dates(9, 20), 0x10e41e19)
  assert_eq(@jobs.dates(2026, 20), 0x02a64521)
}

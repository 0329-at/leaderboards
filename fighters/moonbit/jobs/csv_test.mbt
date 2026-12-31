///|
test "csv" {
  assert_eq(@jobs.csv(1, 20), 0x1ab336bb)
  assert_eq(@jobs.csv(9, 20), 0x0bbafe57)
  assert_eq(@jobs.csv(2026, 20), 0x17b9509d)
}

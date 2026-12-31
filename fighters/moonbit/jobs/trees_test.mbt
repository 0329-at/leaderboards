///|
test "trees" {
  assert_eq(@jobs.trees(1, 4, 2), 0x1675ebf7)
  assert_eq(@jobs.trees(9, 4, 2), 0x176ad8af)
  assert_eq(@jobs.trees(2026, 4, 2), 0xa72148fc)
}

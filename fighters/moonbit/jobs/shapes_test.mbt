///|
test "shapes" {
  assert_eq(@jobs.shapes(1, 2000), 0xe1c9c808)
  assert_eq(@jobs.shapes(9, 2000), 0xf7de4a34)
  assert_eq(@jobs.shapes(2026, 2000), 0x76c67dff)
}

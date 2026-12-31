///|
test "life" {
  assert_eq(@jobs.life(1, 16, 4), 0x63ecb126)
  assert_eq(@jobs.life(9, 16, 4), 0x0d6b5feb)
  assert_eq(@jobs.life(2026, 16, 4), 0xcf00c721)
}

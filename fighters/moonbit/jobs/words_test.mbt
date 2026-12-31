///|
test "words" {
  assert_eq(@jobs.words(1, 100), 0x2cf3dbba)
  assert_eq(@jobs.words(9, 100), 0xb3284208)
  assert_eq(@jobs.words(2026, 100), 0xd96834a6)
}

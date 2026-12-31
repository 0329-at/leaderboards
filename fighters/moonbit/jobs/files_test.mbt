///|
test "files" {
  assert_eq(@jobs.files(1, 20), 0x8540c784)
  assert_eq(@jobs.files(9, 20), 0x49280aa7)
  assert_eq(@jobs.files(2026, 20), 0xf8275eee)
}

import jobs/files

pub fn known_answers_test() {
  assert files.run(1, 20) == 0x8540c784
  assert files.run(9, 20) == 0x49280aa7
  assert files.run(2026, 20) == 0xf8275eee
}

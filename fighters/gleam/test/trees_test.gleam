import jobs/trees

pub fn known_answers_test() {
  assert trees.run(1, 4, 2) == 0x1675ebf7
  assert trees.run(9, 4, 2) == 0x176ad8af
  assert trees.run(2026, 4, 2) == 0xa72148fc
}

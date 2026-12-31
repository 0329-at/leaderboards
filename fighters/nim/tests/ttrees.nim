import std/unittest
import ../jobs/trees

test "trees":
  check run(1, 4, 2) == 0x1675ebf7'u32
  check run(9, 4, 2) == 0x176ad8af'u32
  check run(2026, 4, 2) == 0xa72148fc'u32

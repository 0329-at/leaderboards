import std/unittest
import ../jobs/sort

test "sort":
  check run(1, 100) == 0x4469fb69'u32
  check run(9, 100) == 0xf1ab87d8'u32
  check run(2026, 100) == 0xd0eca2f6'u32

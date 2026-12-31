import std/unittest
import ../jobs/bigint

test "bigint":
  check run(1, 5, 2) == 0xb8b10f3d'u32
  check run(9, 5, 2) == 0x0821646c'u32
  check run(2026, 5, 2) == 0x9079bbb2'u32

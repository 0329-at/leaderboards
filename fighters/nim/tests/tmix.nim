import std/unittest
import ../jobs/mix

test "mix":
  check run(1, 50) == 0x18d7f22c'u32
  check run(9, 50) == 0xa3033a3c'u32
  check run(2026, 50) == 0x8ba33c0d'u32

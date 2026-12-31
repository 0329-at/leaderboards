import std/unittest
import ../jobs/matrix

test "matrix":
  check run(1, 8) == 0x1937b450'u32
  check run(9, 8) == 0x3716b440'u32
  check run(2026, 8) == 0x26c7cb53'u32

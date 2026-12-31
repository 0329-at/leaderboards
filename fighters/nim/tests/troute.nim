import std/unittest
import ../jobs/route

test "route":
  check run(1, 50) == 0x0121baa8'u32
  check run(9, 50) == 0x40d3c8e8'u32
  check run(2026, 50) == 0x5f766293'u32

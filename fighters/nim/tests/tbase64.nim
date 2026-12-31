import std/unittest
import ../jobs/base64

test "base64":
  check run(1, 100) == 0x591991d7'u32
  check run(9, 100) == 0xf282c169'u32
  check run(2026, 100) == 0x0cf7e580'u32

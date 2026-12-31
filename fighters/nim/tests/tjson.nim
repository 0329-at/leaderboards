import std/unittest
import ../jobs/json

test "json":
  check run(1, 20) == 0xf791ede3'u32
  check run(9, 20) == 0x3b2fa895'u32
  check run(2026, 20) == 0x23ed4cba'u32

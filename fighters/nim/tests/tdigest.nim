import std/unittest
import ../jobs/digest

test "digest":
  check run(1, 100, 3) == 0x096af1d8'u32
  check run(9, 100, 3) == 0x26031f4c'u32
  check run(2026, 100, 3) == 0xe3742221'u32

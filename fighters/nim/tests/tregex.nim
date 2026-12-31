import std/unittest
import ../jobs/regex

test "regex":
  check run(1, 50) == 0x87205c18'u32
  check run(9, 50) == 0x6b5d1a4e'u32
  check run(2026, 50) == 0x09eb6b7f'u32

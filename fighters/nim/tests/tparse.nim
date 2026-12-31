import std/unittest
import ../jobs/parse

test "parse":
  check run(1, 50, 2) == 0x918887bd'u32
  check run(9, 50, 2) == 0x2f8d9551'u32
  check run(2026, 50, 2) == 0x8cbe556f'u32

import std/unittest
import ../jobs/markdown

test "markdown":
  check run(1, 40) == 0xadd0e289'u32
  check run(9, 40) == 0xcea4829b'u32
  check run(2026, 40) == 0x2030048c'u32

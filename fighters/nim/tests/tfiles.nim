import std/unittest
import ../jobs/files

test "files":
  check run(1, 20) == 0x8540c784'u32
  check run(9, 20) == 0x49280aa7'u32
  check run(2026, 20) == 0xf8275eee'u32

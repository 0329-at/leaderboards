import std/unittest
import ../jobs/words

test "words":
  check run(1, 100) == 0x2cf3dbba'u32
  check run(9, 100) == 0xb3284208'u32
  check run(2026, 100) == 0xd96834a6'u32

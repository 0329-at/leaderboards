import std/unittest
import ../jobs/lru

test "lru":
  check run(1, 10, 200) == 0xf352ff62'u32
  check run(9, 10, 200) == 0x8b90ff8e'u32
  check run(2026, 10, 200) == 0x72c6d165'u32

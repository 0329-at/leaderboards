import std/unittest
import ../jobs/shapes

test "shapes":
  check run(1, 2000) == 0xe1c9c808'u32
  check run(9, 2000) == 0xf7de4a34'u32
  check run(2026, 2000) == 0x76c67dff'u32

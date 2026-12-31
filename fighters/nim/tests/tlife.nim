import std/unittest
import ../jobs/life

test "life":
  check run(1, 16, 4) == 0x63ecb126'u32
  check run(9, 16, 4) == 0x0d6b5feb'u32
  check run(2026, 16, 4) == 0xcf00c721'u32

import std/unittest
import ../jobs/nbody

test "nbody":
  check run(1, 10) == 0x00347cb1'u32
  check run(9, 10) == 0x0034cda5'u32
  check run(2026, 10) == 0x0037d10c'u32

import std/unittest
import ../jobs/vm

test "vm":
  check run(1, 50) == 0xdda98940'u32
  check run(9, 50) == 0x7d1037e7'u32
  check run(2026, 50) == 0x65ab6881'u32

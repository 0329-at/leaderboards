import std/unittest
import ../jobs/snapshots

test "snapshots":
  check run(1, 50) == 0xe171b969'u32
  check run(9, 50) == 0x099ec980'u32
  check run(2026, 50) == 0x1c7081bd'u32

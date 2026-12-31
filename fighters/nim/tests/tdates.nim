import std/unittest
import ../jobs/dates

test "dates":
  check run(1, 20) == 0xcf77366d'u32
  check run(9, 20) == 0x10e41e19'u32
  check run(2026, 20) == 0x02a64521'u32

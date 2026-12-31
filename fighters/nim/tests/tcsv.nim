import std/unittest
import ../jobs/csv

test "csv":
  check run(1, 20) == 0x1ab336bb'u32
  check run(9, 20) == 0x0bbafe57'u32
  check run(2026, 20) == 0x17b9509d'u32

import std/unittest
import ../jobs/sieve

test "sieve":
  check run(1, 1000) == 0x0e64703d'u32
  check run(9, 1000) == 0xbe299b54'u32
  check run(2026, 1000) == 0x6be20e43'u32

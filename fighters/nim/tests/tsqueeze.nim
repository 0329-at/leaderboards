import std/unittest
import ../jobs/squeeze

test "squeeze":
  check run(1, 200) == 0x49bb9b88'u32
  check run(9, 200) == 0x5bc7375a'u32
  check run(2026, 200) == 0x42df79ba'u32

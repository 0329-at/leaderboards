func run*(seed, steps: uint32): uint32 =
  result = seed
  for i in 0 ..< steps:
    result = (result xor result shr 13) * 1597334677
    result = (result xor result shr 15) + (i xor 2654435761'u32)

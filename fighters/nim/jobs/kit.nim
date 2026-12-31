type Dice* = object
  x*: uint32

func next*(x: uint32): uint32 = x * 1664525 + 1013904223

func roll*(dice: var Dice): uint32 =
  dice.x = next dice.x
  dice.x

func word*(dice: var Dice): string =
  for _ in 1 .. 3 + int(dice.roll shr 30):
    result.add "abcdefghijklmnop"[dice.roll shr 24 and 15]

func fnv*[T: char | byte](data: openArray[T]): uint32 =
  result = 2166136261'u32
  for c in data:
    result = (result xor uint32 c) * 16777619

func fold*(total, n: uint32): uint32 = total * 31 + n

import std/base64
import kit

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var data: string
  for _ in 1 .. n:
    data.add char(dice.roll shr 24)
  let text = encode data
  if decode(text) == data: fnv text else: 0

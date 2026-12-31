import std/tables
import kit

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var counts: CountTable[string]
  for _ in 1 .. n:
    counts.inc dice.word
  for word, count in counts:
    result += fnv(word) * uint32(count * count)
  result = result xor uint32 counts.len

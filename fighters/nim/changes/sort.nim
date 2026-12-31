import std/algorithm
import kit

type Record = tuple[key, id: uint32]

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var records: seq[Record]
  for i in 0 ..< n:
    records.add (dice.roll shr 20, i)
  records.sort do (a, b: Record) -> int:
    cmp((a.key, b.id), (b.key, a.id))
  for (key, id) in records:
    result = fold(result, id xor key)

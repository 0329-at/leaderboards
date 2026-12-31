import std/[algorithm, sequtils, tables]
import kit

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var counts: CountTable[string]
  for _ in 1 .. n:
    counts.inc dice.word
  for (count, word) in counts.pairs.toSeq.mapIt((-it[1], it[0])).sorted[0 .. 9]:
    result = fold(result, fnv(word) + uint32 -count)

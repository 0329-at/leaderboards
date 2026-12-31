import std/[sequtils, sugar]
import kit

func square(dice: var Dice, n: uint32): seq[seq[float]] =
  newSeqWith(int n, newSeqWith(int n, float((dice.roll shr 8) mod 1000)))

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  let a = dice.square n
  let b = dice.square n
  let turned = collect:
    for i in 0 ..< n:
      b.mapIt(it[i])
  for row in a:
    for column in turned:
      var cell = 0.0
      for i, p in row:
        cell += p * column[i]
      result = fold(result, uint32 cell)

import pkg/bigints
import kit

func product(dice: var Dice, n: uint32): BigInt =
  result = 1.initBigInt
  for _ in 1 .. n:
    result *= initBigInt(dice.roll or 1)

func run*(seed, n, rounds: uint32): uint32 =
  var dice = Dice(x: seed)
  for _ in 1 .. rounds:
    let a = dice.product n
    let b = dice.product n
    result = fold(result, fnv $(a * b.succ))

import pkg/checksums/sha2
import kit

func run*(seed, n, rounds: uint32): uint32 =
  var dice = Dice(x: seed)
  var data = newSeq[char](n)
  for c in data.mitems:
    c = char(dice.roll shr 24)
  var hash = Sha_256.secureHash data
  for _ in 1 .. rounds:
    hash = Sha_256.secureHash hash
  for c in hash[0 .. 3]:
    result = result shl 8 or uint32 c

import std/strutils
import pkg/regex
import kit

const pattern = re2"[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)"

func piece(dice: var Dice): string =
  let kind = dice.roll shr 30
  result = dice.word
  if kind in [0'u32, 2]:
    result.add $(dice.roll shr 20 and 255)
  if kind < 3:
    result.add '@' & dice.word & '.'
    result.add if kind == 2: "xyz" else: ["com", "org", "net"][dice.roll mod 3]

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var pieces: seq[string]
  for _ in 1 .. n:
    pieces.add dice.piece
  for bounds in pieces.join(" ").findAllBounds pattern:
    result = fold(result, uint32 bounds.b + 1)

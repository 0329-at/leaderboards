import std/os
import kit

const Path = "chore.txt"

proc run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var text: string
  for _ in 1 .. n:
    text.add dice.word & '\n'
  writeFile(Path, text)
  for line in lines Path:
    result = fold(result, fnv line)
  removeFile Path

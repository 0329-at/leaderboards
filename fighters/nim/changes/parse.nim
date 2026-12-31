import std/[parseutils, strutils]
import kit

func sheet(dice: var Dice, terms: uint32): string =
  var depth = 0
  for i in 0 ..< terms:
    if i > 0:
      result.add [" + ", " - ", " * ", " / "][dice.roll shr 28 and 3]
    if dice.roll shr 30 == 0 and depth < 8:
      result.add '('
      inc depth
    let value = dice.roll
    result.add if value shr 28 == 0: "x" else: $(value shr 8 and 65535)
    if dice.roll shr 30 == 0 and depth > 0:
      result.add ')'
      dec depth
  result.add ')'.repeat depth

type Parser = object
  text: string
  at: int
  x: uint32

func peek(p: var Parser): char =
  ## Skips blanks and returns the next character, or a zero at the end.
  p.at += p.text.skipWhitespace p.at
  if p.at < p.text.len: p.text[p.at] else: '\0'

func expression(p: var Parser): uint32

func factor(p: var Parser): uint32 =
  case p.peek
  of 'x':
    inc p.at
    result = p.x
  of '(':
    inc p.at
    result = p.expression
    discard p.peek
    inc p.at
  else:
    var value: uint
    p.at += p.text.parseUInt(value, p.at)
    result = uint32 value

func term(p: var Parser): uint32 =
  result = p.factor
  while true:
    case p.peek
    of '*':
      inc p.at
      result *= p.factor
    of '/':
      inc p.at
      let by = p.factor
      if by == 0:
        raise newException(ValueError, "division by zero")
      result = result div by
    else: break

func expression(p: var Parser): uint32 =
  result = p.term
  while true:
    case p.peek
    of '+':
      inc p.at
      result += p.term
    of '-':
      inc p.at
      result -= p.term
    else: break

func run*(seed, terms, rounds: uint32): uint32 =
  var dice = Dice(x: seed)
  var parser = Parser(text: dice.sheet terms)
  for r in 0 ..< rounds:
    parser.at = 0
    parser.x = seed + r
    let value =
      try: parser.expression
      except ValueError: 57005
    result = result * 33 + value

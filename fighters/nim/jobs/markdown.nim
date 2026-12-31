import std/[strformat, strutils]
import kit

func phrase(dice: var Dice): string =
  for i in 0 ..< 3 + dice.roll shr 29:
    if i > 0:
      result.add ' '
    case dice.roll shr 28
    of 0: result.add &"**{dice.word}**"
    of 1: result.add &"`{dice.word}`"
    of 2: result.add '<'
    of 3: result.add '&'
    else: result.add dice.word

func document(dice: var Dice, blocks: uint32): string =
  var lines: seq[string]
  for _ in 1 .. blocks:
    case dice.roll shr 29
    of 0:
      let marks = '#'.repeat 1 + dice.roll shr 30 mod 3
      lines.add marks & ' ' & dice.phrase
    of 1 .. 3: lines.add "- " & dice.phrase
    of 4: lines.add ""
    else: lines.add dice.phrase
  lines.join "\n"

func inline(text: string): string =
  var bold, code = false
  var at = 0
  while at < text.len:
    case text[at]
    of '`':
      code = not code
      result.add if code: "<code>" else: "</code>"
    of '<': result.add "&lt;"
    of '&': result.add "&amp;"
    elif text.continuesWith("**", at):
      bold = not bold
      result.add if bold: "<b>" else: "</b>"
      inc at
    else: result.add text[at]
    inc at

func render(text: string): string =
  var listed = false
  for line in text.split '\n':
    let item = line.startsWith "- "
    if item != listed:
      result.add if item: "<ul>\n" else: "</ul>\n"
      listed = item
    if item:
      result.add &"<li>{inline line[2 .. ^1]}</li>\n"
    elif line.startsWith '#':
      let level = line.find ' '
      result.add &"<h{level}>{inline line[level + 1 .. ^1]}</h{level}>\n"
    elif line != "":
      result.add &"<p>{inline line}</p>\n"
  if listed:
    result.add "</ul>\n"

func run*(seed, blocks: uint32): uint32 =
  var dice = Dice(x: seed)
  fnv render(dice.document blocks)

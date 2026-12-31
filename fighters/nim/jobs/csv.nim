import std/[parsecsv, streams, strutils, tables]
import kit

const Cities = ["cairo", "lima", "oslo", "tokyo"]

func cell(text: string): string =
  if text.contains {',', '"', '\n'}: '"' & text.replace("\"", "\"\"") & '"' else: text

func table(dice: var Dice, n: uint32): string =
  result = "city,note,amount\n"
  for _ in 1 .. n:
    let city = Cities[dice.roll shr 30]
    let quoted = dice.roll shr 31 == 1
    var note = dice.word
    if quoted:
      note.add ", \"" & dice.word & '"'
    result.add [city, cell note, $(dice.roll shr 20)].join(",") & '\n'

proc run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var sums: CountTable[string]
  var rows: CsvParser
  rows.open(newStringStream dice.table n, "table")
  rows.readHeaderRow
  while rows.readRow:
    sums.inc(rows.rowEntry "city", rows.rowEntry("amount").parseInt + rows.rowEntry("note").len)
  for city in Cities:
    result = fold(result, uint32 sums[city])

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
    let amount = $(dice.roll shr 20)
    result.add [city, cell note, if dice.roll shr 29 == 0: "n/a" else: amount].join(",") & '\n'

proc run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var sums: CountTable[string]
  var bad: seq[uint32]
  var rows: CsvParser
  rows.open(newStringStream dice.table n, "table")
  rows.readHeaderRow
  while rows.readRow:
    let amount = rows.rowEntry "amount"
    if amount == "n/a":
      bad.add uint32 rows.processedRows - 1
    else:
      sums.inc(rows.rowEntry "city", amount.parseInt + rows.rowEntry("note").len)
  for city in Cities:
    result = fold(result, uint32 sums[city])
  for number in bad:
    result = fold(result, number)

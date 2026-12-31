module Csv

open FSharp.Data
open Dice

type Table = CsvProvider<"city,note,amount\noslo,text,1", Schema=",,string">

let cities = [| "cairo"; "lima"; "oslo"; "tokyo" |]

let row (dice: Dice) =
    let city = cities[int (dice.Roll() >>> 30)]
    let quoted = dice.Roll() >>> 31 = 1u
    let word = dice.Word()
    let note = if quoted then $"{word}, \"{dice.Word()}\"" else word
    let amount = string (dice.Roll() >>> 20)
    Table.Row(city, note, (if dice.Roll() >>> 29 = 0u then "n/a" else amount))

let run seed n =
    let dice = Dice seed
    let text = (new Table(List.init n (fun _ -> row dice))).SaveToString()
    let rows = Table.Parse(text).Rows |> Seq.toArray

    let bad =
        [
            for i, row in Seq.indexed rows do
                if row.Amount = "n/a" then
                    i + 1
        ]

    let sums =
        [
            for city in cities ->
                rows
                |> Array.filter (fun row -> row.City = city && row.Amount <> "n/a")
                |> Array.sumBy (fun row -> int row.Amount + row.Note.Length)
        ]

    List.fold (fun total sum -> chain total (uint32 sum)) 0u (sums @ bad)

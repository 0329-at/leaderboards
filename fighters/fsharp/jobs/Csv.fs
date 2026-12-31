module Csv

open FSharp.Data
open Dice

type Table = CsvProvider<"city,note,amount\noslo,text,1">

let cities = [| "cairo"; "lima"; "oslo"; "tokyo" |]

let row (dice: Dice) =
    let city = cities[int (dice.Roll() >>> 30)]
    let quoted = dice.Roll() >>> 31 = 1u
    let word = dice.Word()
    let note = if quoted then $"{word}, \"{dice.Word()}\"" else word
    Table.Row(city, note, int (dice.Roll() >>> 20))

let run seed n =
    let dice = Dice seed
    let text = (new Table(List.init n (fun _ -> row dice))).SaveToString()
    let rows = Table.Parse(text).Rows |> Seq.toArray

    let sums =
        [
            for city in cities ->
                rows
                |> Array.filter (fun row -> row.City = city)
                |> Array.sumBy (fun row -> row.Amount + row.Note.Length)
        ]

    List.fold (fun total sum -> chain total (uint32 sum)) 0u sums

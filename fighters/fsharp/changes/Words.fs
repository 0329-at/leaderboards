module Words

open System.Collections.Generic
open Dice

let run seed n =
    let dice = Dice seed
    let counts = Dictionary()

    for _ in 1..n do
        let word = dice.Word()
        counts[word] <- 1u + counts.GetValueOrDefault word

    let mutable total = 0u

    for KeyValue(word, count) in
        counts
        |> Seq.sortBy (fun (KeyValue(word, count)) -> -int count, word)
        |> Seq.truncate 10 do
        total <- chain total (fnvText word + count)

    total

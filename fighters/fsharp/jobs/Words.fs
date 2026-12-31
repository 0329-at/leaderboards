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

    for KeyValue(word, count) in counts do
        total <- total + fnvText word * count * count

    total ^^^ uint32 counts.Count

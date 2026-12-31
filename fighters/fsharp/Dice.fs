module Dice

open System
open System.Text

let roll x = x * 1664525u + 1013904223u

type Dice(seed) =
    let mutable x = seed

    member _.Roll() =
        x <- roll x
        x

    member dice.Word() =
        String(Array.init (3 + int (dice.Roll() >>> 30)) (fun _ -> 'a' + char (dice.Roll() >>> 24 &&& 15u)))

let fnv (data: byte[]) =
    let mutable h = 2166136261u

    for b in data do
        h <- (h ^^^ uint32 b) * 16777619u

    h

let fnvText (text: string) = fnv (Encoding.UTF8.GetBytes text)

/// One step of the answer that nearly every job folds its numbers into.
let chain total number = total * 31u + number

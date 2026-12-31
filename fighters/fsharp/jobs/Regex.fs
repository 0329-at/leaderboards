module Regex

open System.Text.RegularExpressions
open Dice

let pattern =
    lazy Regex(@"[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)", RegexOptions.Compiled)

let piece (dice: Dice) =
    let kind = dice.Roll() >>> 30
    let word = dice.Word()

    let number =
        if kind % 2u = 0u then
            string (dice.Roll() >>> 20 &&& 255u)
        else
            ""

    match kind with
    | 3u -> word
    | 2u -> $"{word}{number}@{dice.Word()}.xyz"
    | _ ->
        $"{word}{number}@{dice.Word()}."
        + [| "com"; "org"; "net" |][int (dice.Roll() % 3u)]

let run seed n =
    let dice = Dice seed
    let letter = String.concat " " (Seq.init n (fun _ -> piece dice))

    pattern.Value.Matches letter
    |> Seq.fold (fun total found -> chain total (uint32 (found.Index + found.Length))) 0u

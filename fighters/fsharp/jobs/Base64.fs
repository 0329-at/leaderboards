module Base64

open System
open Dice

let run seed n =
    let dice = Dice seed
    let data = Array.init n (fun _ -> byte (dice.Roll() >>> 24))
    let text = Convert.ToBase64String data

    if Convert.FromBase64String text = data then
        fnvText text
    else
        0u

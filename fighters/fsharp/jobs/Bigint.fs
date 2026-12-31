module Bigint

open Dice

let run seed n rounds =
    let dice = Dice seed

    let product () =
        Seq.init n (fun _ -> bigint (dice.Roll() ||| 1u)) |> Seq.fold (*) 1I

    let mutable total = 0u

    for _ in 1..rounds do
        let a = product ()
        let b = product ()
        total <- chain total (fnvText (string (a * (b + 1I))))

    total

module Matrix

open Dice

let run seed n =
    let dice = Dice seed

    let square () =
        Array.init n (fun _ -> Array.init n (fun _ -> float ((dice.Roll() >>> 8) % 1000u)))

    let a = square ()
    let columns = Array.transpose (square ())
    let mutable total = 0u

    for row in a do
        for column in columns do
            let mutable cell = 0.0

            for k in 0 .. row.Length - 1 do
                cell <- cell + row[k] * column[k]

            total <- chain total (uint32 cell)

    total

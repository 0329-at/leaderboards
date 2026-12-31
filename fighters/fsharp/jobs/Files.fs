module Files

open System.IO
open Dice

let run seed n =
    let dice = Dice seed
    let path = "chore.txt"
    File.WriteAllLines(path, Seq.init n (fun _ -> dice.Word()))

    let total =
        File.ReadLines path
        |> Seq.fold (fun total line -> chain total (fnvText line)) 0u

    File.Delete path
    total

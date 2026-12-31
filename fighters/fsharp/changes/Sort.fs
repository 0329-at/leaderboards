module Sort

open Dice

[<Struct>]
type Record = { Key: uint32; Id: uint32 }

let run seed n =
    let dice = Dice seed

    List.init n (fun i ->
        {
            Key = dice.Roll() >>> 20
            Id = uint32 i
        })
    |> List.sortBy (fun record -> record.Key, -int record.Id)
    |> List.fold (fun total record -> chain total (record.Id ^^^ record.Key)) 0u

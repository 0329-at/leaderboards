module Json

open System.Text.Json
open Dice

type Person =
    {
        Id: int
        Name: string
        Score: uint32
        Good: bool
        Tags: string[]
    }

let person (dice: Dice) id =
    {
        Id = id
        Name = dice.Word()
        Score = dice.Roll() >>> 12
        Good = dice.Roll() >>> 31 = 1u
        Tags = Array.init (int (dice.Roll() >>> 30)) (fun _ -> dice.Word())
    }

let run seed n =
    let text = JsonSerializer.Serialize(Array.init n (person (Dice seed)))

    JsonSerializer.Deserialize<Person[]> text
    |> Array.fold
        (fun total person ->
            chain total (uint32 (person.Id + person.Name.Length + person.Tags.Length))
            + if person.Good then person.Score else 0u)
        0u

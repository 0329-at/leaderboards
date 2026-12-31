module Lru

open System.Collections.Generic
open Dice

[<Struct>]
type Entry =
    {
        Key: uint32
        Value: uint32
        Since: int
    }

type Cache(room) =
    let places = Dictionary<uint32, LinkedListNode<Entry>>()
    let entries = LinkedList<Entry>()

    member _.Get key now =
        match places.TryGetValue key with
        | true, node when now - node.Value.Since >= room ->
            entries.Remove node
            places.Remove key |> ignore
            ValueNone
        | true, node ->
            entries.Remove node
            entries.AddLast node
            ValueSome node.Value.Value
        | _ -> ValueNone

    member _.Put entry =
        if places.Count = room then
            places.Remove entries.First.Value.Key |> ignore
            entries.RemoveFirst()

        places[entry.Key] <- entries.AddLast entry

let run seed room steps =
    let dice = Dice seed
    let cache = Cache room
    let mutable total = 0u

    for now in 1..steps do
        let x = dice.Roll()
        let key = (x >>> 8) % (uint32 room * 2u)

        let value =
            match cache.Get key now with
            | ValueSome value -> value
            | ValueNone ->
                cache.Put { Key = key; Value = x; Since = now }
                1u

        total <- chain total value

    total

module Squeeze

open System.Collections.Generic
open Dice

type Tree =
    | Leaf of byte
    | Fork of Tree * Tree

let plant data =
    let queue = PriorityQueue()

    for value, count in Array.countBy id data do
        queue.Enqueue(Leaf value, struct (count, int value))

    let rec join id =
        match queue.TryDequeue() with
        | true, left, struct (some, _) when queue.Count > 0 ->
            let _, right, struct (more, _) = queue.TryDequeue()
            queue.Enqueue(Fork(left, right), struct (some + more, id))
            join (id + 1)
        | _, tree, _ -> tree

    join 256

let codes tree =
    let table = Array.zeroCreate 256

    let rec visit tree bits size =
        match tree with
        | Leaf value -> table[int value] <- struct (bits, size)
        | Fork(left, right) ->
            visit left (bits <<< 1) (size + 1)
            visit right (bits <<< 1 ||| 1) (size + 1)

    visit tree 0 0
    table

let pack data (table: struct (int * int)[]) =
    let out = ResizeArray()
    let mutable hold, held, total = 0, 0, 0

    for value in data do
        let struct (bits, size) = table[int value]
        hold <- hold <<< size ||| bits
        held <- held + size
        total <- total + size

        while held >= 8 do
            held <- held - 8
            out.Add(byte (hold >>> held))

    if held > 0 then
        out.Add(byte (hold <<< 8 - held))

    out.ToArray(), total

let unpack (packed: byte[]) total tree =
    let out = ResizeArray()
    let mutable node = tree

    for i in 0 .. total - 1 do
        match node with
        | Fork(left, right) ->
            node <-
                if packed[i >>> 3] >>> 7 - (i &&& 7) &&& 1uy = 1uy then
                    right
                else
                    left
        | Leaf _ -> ()

        match node with
        | Leaf value ->
            out.Add value
            node <- tree
        | Fork _ -> ()

    out.ToArray()

let run seed n =
    let dice = Dice seed
    let data = Array.init n (fun _ -> byte ((dice.Roll() &&& dice.Roll()) >>> 28))
    let tree = plant data
    let packed, total = pack data (codes tree)

    if unpack packed total tree = data then
        fnv packed ^^^ uint32 total
    else
        0u

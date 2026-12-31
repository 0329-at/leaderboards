module Trees

open Dice

type Tree =
    | Leaf of uint32
    | Node of uint32 * Tree * Tree

let rec grow depth x =
    if depth = 0 then
        Leaf x
    else
        let next = roll x
        Node(x, grow (depth - 1) next, grow (depth - 1) (next + 1u))

let rec sum tree =
    match tree with
    | Leaf x -> x
    | Node(x, left, right) -> (sum left * 31u ^^^ sum right) + x

let run seed depth rounds =
    let kept = grow depth seed
    let mutable total = 0u

    for r in 0 .. rounds - 1 do
        total <- total * 33u + sum (grow depth (seed + uint32 r))

    total ^^^ sum kept

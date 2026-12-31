module Snapshots

open Dice

type Tree =
    | Empty
    | Node of uint32 * Tree * Tree

/// Returns a new tree and leaves the old one as it was.
let rec insert tree key =
    match tree with
    | Empty -> Node(key, Empty, Empty)
    | Node(k, left, right) when key < k -> Node(k, insert left key, right)
    | Node(k, left, right) when key > k -> Node(k, left, insert right key)
    | _ -> tree

let rec find key last tree =
    match tree with
    | Node(k, left, right) when last <> key -> find key k (if key < k then left else right)
    | _ -> last

let run seed n =
    let dice = Dice seed
    let versions = Array.init n (fun _ -> dice.Roll() >>> 12) |> Array.scan insert Empty
    let mutable total = 0u

    for _ in 1..n do
        let version = versions[1 + int (dice.Roll() % uint32 n)]
        total <- chain total (find (dice.Roll() >>> 12) 0u version)

    total

module Digest

open System.Buffers.Binary
open System.Security.Cryptography
open Dice

let run seed n rounds =
    let dice = Dice seed

    let mutable data =
        SHA256.HashData(Array.init n (fun _ -> byte (dice.Roll() >>> 24)))

    for _ in 1..rounds do
        data <- SHA256.HashData data

    BinaryPrimitives.ReadUInt32BigEndian data

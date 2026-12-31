module Sieve

open Dice

let run seed n =
    let top = n + int (seed % 1000u)
    let crossed = Array.zeroCreate (top + 1)
    let mutable total = 0u

    for i in 2..top do
        if not crossed[i] then
            total <- chain total (uint32 i)

            if i <= top / i then
                for k in i * i .. i .. top do
                    crossed[k] <- true

    total

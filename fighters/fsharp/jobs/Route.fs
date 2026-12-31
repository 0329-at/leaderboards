module Route

open System.Collections.Generic
open Dice

let run seed n =
    let dice = Dice seed

    let roads =
        Array.init n (fun i ->
            [|
                for _ in 1..4 do
                    struct (int (dice.Roll() % uint32 n), 1 + int (dice.Roll() >>> 24))
                struct ((i + 1) % n, 200)
            |])

    let best = Array.create n System.Int32.MaxValue
    let queue = PriorityQueue()

    let reach far place =
        if far < best[place] then
            best[place] <- far
            queue.Enqueue(place, far)

    let rec walk () =
        match queue.TryDequeue() with
        | true, at, far ->
            if far = best[at] then
                for struct (place, cost) in roads[at] do
                    reach (far + cost) place

            walk ()
        | _ -> ()

    reach 0 0
    walk ()
    Array.fold (fun total far -> chain total (uint32 far)) 0u best

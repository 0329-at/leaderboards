module Life

open Dice

let step (grid: int[][]) =
    let size = grid.Length

    Array.init size (fun y ->
        let above, row, below = grid[(y + size - 1) % size], grid[y], grid[(y + 1) % size]

        Array.init size (fun x ->
            let left, right = (x + size - 1) % size, (x + 1) % size

            match
                above[left]
                + above[x]
                + above[right]
                + row[left]
                + row[right]
                + below[left]
                + below[x]
                + below[right]
            with
            | 3 -> 1
            | 2 -> row[x]
            | _ -> 0))

let run seed size rounds =
    let dice = Dice seed

    let mutable grid =
        Array.init size (fun _ -> Array.init size (fun _ -> if dice.Roll() >>> 30 = 0u then 1 else 0))

    for _ in 1..rounds do
        grid <- step grid

    Array.fold (Array.fold (fun total cell -> chain total (uint32 cell))) 0u grid

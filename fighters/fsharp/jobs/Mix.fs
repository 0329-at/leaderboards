module Mix

let run seed steps =
    let mutable x = seed

    for i in 0 .. steps - 1 do
        x <- (x ^^^ (x >>> 13)) * 1597334677u
        x <- (x ^^^ (x >>> 15)) + (uint32 i ^^^ 2654435761u)

    x

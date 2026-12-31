module Dates

open System
open Dice

let start = DateOnly(1970, 1, 1)

let run seed n =
    let dice = Dice seed
    let mutable total = 0u

    for _ in 1..n do
        let day = start.AddDays(int (dice.Roll() % 40000u))
        let text = day.ToString "yyyy-MM-dd"

        if DateOnly.Parse text <> day then
            failwith text

        let weekday = (int day.DayOfWeek + 6) % 7 + 1
        total <- chain total (fnvText $"{text} {string weekday}")

    total

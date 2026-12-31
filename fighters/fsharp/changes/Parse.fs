module Parse

open System
open Dice

let sheet seed terms =
    let dice = Dice seed
    let text = ResizeArray()
    let mutable depth = 0

    for i in 1..terms do
        if i > 1 then
            text.Add([| " + "; " - "; " * "; " / " |][int (dice.Roll() >>> 28 &&& 3u)])

        if dice.Roll() >>> 30 = 0u && depth < 8 then
            text.Add "("
            depth <- depth + 1

        let value = dice.Roll()

        text.Add(
            if value >>> 28 = 0u then
                "x"
            else
                string (value >>> 8 &&& 65535u)
        )

        if dice.Roll() >>> 30 = 0u && depth > 0 then
            text.Add ")"
            depth <- depth - 1

    String.concat "" text + String.replicate depth ")"

type Parser(text: string, x) =
    let mutable at = 0

    /// Skips blanks and returns the next character, or a zero at the end.
    let rec peek () =
        if at = text.Length then
            '\000'
        elif text[at] = ' ' then
            at <- at + 1
            peek ()
        else
            text[at]

    let skip () = at <- at + 1

    let rec factor () =
        match peek () with
        | 'x' ->
            skip ()
            x
        | '(' ->
            skip ()
            let value = expression ()
            peek () |> ignore
            skip ()
            value
        | _ ->
            let start = at

            while at < text.Length && Char.IsDigit text[at] do
                skip ()

            UInt32.Parse(text.AsSpan(start, at - start))

    and products value =
        match peek () with
        | '*' ->
            skip ()
            products (value * factor ())
        | '/' ->
            skip ()
            products (value / factor ())
        | _ -> value

    and sums value =
        match peek () with
        | '+' ->
            skip ()
            sums (value + products (factor ()))
        | '-' ->
            skip ()
            sums (value - products (factor ()))
        | _ -> value

    and expression () = sums (products (factor ()))

    member _.Value = expression ()

let run seed terms rounds =
    let text = sheet seed terms
    let mutable total = 0u

    for r in 0 .. rounds - 1 do
        let value =
            try
                Parser(text, seed + uint32 r).Value
            with :? DivideByZeroException ->
                57005u

        total <- total * 33u + value

    total

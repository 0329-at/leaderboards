module Markdown

open System
open System.Text
open Dice

let phrase (dice: Dice) =
    String.concat
        " "
        [
            for _ in 1 .. 3 + int (dice.Roll() >>> 29) ->
                match dice.Roll() >>> 28 with
                | 0u -> $"**{dice.Word()}**"
                | 1u -> $"`{dice.Word()}`"
                | 2u -> "<"
                | 3u -> "&"
                | _ -> dice.Word()
        ]

let row (dice: Dice) =
    "| "
    + String.concat " | " [ for _ in 0u .. 1u + (dice.Roll() >>> 31) -> phrase dice ]
    + " |"

let document (dice: Dice) blocks =
    String.concat
        "\n"
        [
            for _ in 1..blocks ->
                match dice.Roll() >>> 29 with
                | 0u -> String.replicate (1 + int (dice.Roll() >>> 30) % 3) "#" + " " + phrase dice
                | 1u
                | 2u
                | 3u -> "- " + phrase dice
                | 4u -> ""
                | 5u -> row dice
                | _ -> phrase dice
        ]

let inlined (text: string) =
    let out = StringBuilder()
    let mutable bold, code, at = false, false, 0

    while at < text.Length do
        match text[at] with
        | '*' when at + 1 < text.Length && text[at + 1] = '*' ->
            bold <- not bold
            at <- at + 1
            out.Append(if bold then "<b>" else "</b>")
        | '`' ->
            code <- not code
            out.Append(if code then "<code>" else "</code>")
        | '<' -> out.Append "&lt;"
        | '&' -> out.Append "&amp;"
        | c -> out.Append c
        |> ignore

        at <- at + 1

    out.ToString()

let render (text: string) =
    let out = StringBuilder()
    let put (html: string) = out.Append(html).Append '\n' |> ignore
    let mutable inside = ""

    for line in text.Split '\n' do
        let around =
            if line.StartsWith '-' then "ul"
            elif line.StartsWith '|' then "table"
            else ""

        if around <> inside then
            if inside <> "" then
                put $"</{inside}>"

            if around <> "" then
                put $"<{around}>"

            inside <- around

        if around = "table" then
            let cells =
                [
                    for cell in line[2 .. line.Length - 3].Split " | " -> $"<td>{inlined cell}</td>"
                ]

            put $"<tr>{String.Concat cells}</tr>"
        elif around = "ul" then
            put $"<li>{inlined line[2..]}</li>"
        elif line.StartsWith '#' then
            let level = line.IndexOf ' '
            put $"<h{string level}>{inlined line[level + 1 ..]}</h{string level}>"
        elif line <> "" then
            put $"<p>{inlined line}</p>"

    if inside <> "" then
        put $"</{inside}>"

    out.ToString()

let run seed blocks =
    fnvText (render (document (Dice seed) blocks))

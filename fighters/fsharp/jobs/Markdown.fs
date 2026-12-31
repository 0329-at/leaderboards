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
    let mutable listed = false

    for line in text.Split '\n' do
        let item = line.StartsWith '-'

        if item <> listed then
            put (if item then "<ul>" else "</ul>")
            listed <- item

        if item then
            put $"<li>{inlined line[2..]}</li>"
        elif line.StartsWith '#' then
            let level = line.IndexOf ' '
            put $"<h{string level}>{inlined line[level + 1 ..]}</h{string level}>"
        elif line <> "" then
            put $"<p>{inlined line}</p>"

    if listed then
        put "</ul>"

    out.ToString()

let run seed blocks =
    fnvText (render (document (Dice seed) blocks))

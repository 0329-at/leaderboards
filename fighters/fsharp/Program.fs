module Program

let answer (question: string) =
    let words = question.Split ' '
    let seed = uint32 words[1]

    match words[0], [ for size in words[2..] -> int size ] with
    | "mix", [ steps ] -> Mix.run seed steps
    | "nbody", [ steps ] -> Nbody.run seed steps
    | "matrix", [ n ] -> Matrix.run seed n
    | "sieve", [ n ] -> Sieve.run seed n
    | "sort", [ n ] -> Sort.run seed n
    | "words", [ n ] -> Words.run seed n
    | "route", [ n ] -> Route.run seed n
    | "life", [ size; rounds ] -> Life.run seed size rounds
    | "trees", [ depth; rounds ] -> Trees.run seed depth rounds
    | "shapes", [ steps ] -> Shapes.run seed steps
    | "lru", [ room; steps ] -> Lru.run seed room steps
    | "snapshots", [ n ] -> Snapshots.run seed n
    | "parse", [ terms; rounds ] -> Parse.run seed terms rounds
    | "vm", [ loops ] -> Vm.run seed loops
    | "markdown", [ blocks ] -> Markdown.run seed blocks
    | "squeeze", [ n ] -> Squeeze.run seed n
    | "regex", [ n ] -> Regex.run seed n
    | "bigint", [ n; rounds ] -> Bigint.run seed n rounds
    | "json", [ n ] -> Json.run seed n
    | "digest", [ n; rounds ] -> Digest.run seed n rounds
    | "csv", [ n ] -> Csv.run seed n
    | "base64", [ n ] -> Base64.run seed n
    | "dates", [ n ] -> Dates.run seed n
    | "files", [ n ] -> Files.run seed n
    | _ -> failwith question

[<EntryPoint>]
let main _ =
    Seq.initInfinite (fun _ -> stdin.ReadLine())
    |> Seq.takeWhile (isNull >> not)
    |> Seq.iter (fun question -> stdout.WriteLine((answer question).ToString "x8"))

    0

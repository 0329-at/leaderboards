use std.io
use std.str
use std.sys
use jobs.kit.{hex8}
use jobs.mix
use jobs.nbody
use jobs.matrix
use jobs.sieve
use jobs.sort
use jobs.words
use jobs.route
use jobs.life
use jobs.trees
use jobs.shapes
use jobs.lru
use jobs.snapshots
use jobs.parse
use jobs.vm
use jobs.markdown
use jobs.squeeze
use jobs.regex
use jobs.bigint
use jobs.json
use jobs.digest
use jobs.csv
use jobs.base64
use jobs.dates
use jobs.files

fn main() {
    while true {
        let line = str.trim(sys.read_stdin_line())
        if str.len(line) == 0 {
            if sys.stdin_eof() { break }
            continue
        }
        let parts = str.split(line, " ")
        let job = parts.get(0)
        let a = str.parse_i64_or(parts.get(1), 0)
        let b = str.parse_i64_or(parts.get(2), 0)
        let c = if parts.len() > 3 { str.parse_i64_or(parts.get(3), 0) } else { 0 }
        let ans = match job {
            "mix" => mix.run(a, b),
            "nbody" => nbody.run(a, b),
            "matrix" => matrix.run(a, b),
            "sieve" => sieve.run(a, b),
            "sort" => sort.run(a, b),
            "words" => words.run(a, b),
            "route" => route.run(a, b),
            "life" => life.run(a, b, c),
            "trees" => trees.run(a, b, c),
            "shapes" => shapes.run(a, b),
            "lru" => lru.run(a, b, c),
            "snapshots" => snapshots.run(a, b),
            "parse" => parse.run(a, b, c),
            "vm" => vm.run(a, b),
            "markdown" => markdown.run(a, b),
            "squeeze" => squeeze.run(a, b),
            "regex" => regex.run(a, b),
            "bigint" => bigint.run(a, b, c),
            "json" => json.run(a, b),
            "digest" => digest.run(a, b, c),
            "csv" => csv.run(a, b),
            "base64" => base64.run(a, b),
            "dates" => dates.run(a, b),
            "files" => files.run(a, b),
            _ => 0,
        }
        io.println(hex8(ans))
        io.flush()
    }
}

import gleam/int
import gleam/io
import gleam/list
import gleam/string
import in
import jobs/base64
import jobs/bigint
import jobs/csv
import jobs/dates
import jobs/digest
import jobs/files
import jobs/json
import jobs/kit
import jobs/life
import jobs/lru
import jobs/markdown
import jobs/matrix
import jobs/mix
import jobs/nbody
import jobs/parse
import jobs/regex
import jobs/route
import jobs/shapes
import jobs/sieve
import jobs/snapshots
import jobs/sort
import jobs/squeeze
import jobs/trees
import jobs/vm
import jobs/words

pub fn main() -> Nil {
  case in.read_line() {
    Ok(line) -> {
      kit.wrap(answer(line))
      |> int.to_base16
      |> string.lowercase
      |> string.pad_start(8, "0")
      |> io.println
      main()
    }
    Error(_) -> Nil
  }
}

fn answer(line: String) -> Int {
  let assert [job, ..numbers] = string.split(string.trim(line), " ")
  let assert Ok(numbers) = list.try_map(numbers, int.parse)
  case job, numbers {
    "base64", [seed, n] -> base64.run(seed, n)
    "bigint", [seed, n, rounds] -> bigint.run(seed, n, rounds)
    "csv", [seed, n] -> csv.run(seed, n)
    "dates", [seed, n] -> dates.run(seed, n)
    "digest", [seed, n, rounds] -> digest.run(seed, n, rounds)
    "files", [seed, n] -> files.run(seed, n)
    "json", [seed, n] -> json.run(seed, n)
    "life", [seed, size, rounds] -> life.run(seed, size, rounds)
    "lru", [seed, room, steps] -> lru.run(seed, room, steps)
    "markdown", [seed, blocks] -> markdown.run(seed, blocks)
    "matrix", [seed, n] -> matrix.run(seed, n)
    "mix", [seed, steps] -> mix.run(seed, steps)
    "nbody", [seed, steps] -> nbody.run(seed, steps)
    "parse", [seed, terms, rounds] -> parse.run(seed, terms, rounds)
    "regex", [seed, n] -> regex.run(seed, n)
    "route", [seed, n] -> route.run(seed, n)
    "shapes", [seed, steps] -> shapes.run(seed, steps)
    "sieve", [seed, n] -> sieve.run(seed, n)
    "snapshots", [seed, n] -> snapshots.run(seed, n)
    "sort", [seed, n] -> sort.run(seed, n)
    "squeeze", [seed, n] -> squeeze.run(seed, n)
    "trees", [seed, depth, rounds] -> trees.run(seed, depth, rounds)
    "vm", [seed, loops] -> vm.run(seed, loops)
    "words", [seed, n] -> words.run(seed, n)
    _, _ -> panic as "no such job"
  }
}

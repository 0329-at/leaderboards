import gleam/dict
import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import gsv
import jobs/kit

fn city(number: Int) -> String {
  case number {
    0 -> "cairo"
    1 -> "lima"
    2 -> "oslo"
    _ -> "tokyo"
  }
}

fn row(x: Int) -> #(List(String), Int) {
  let place = kit.roll(x)
  let quoted = kit.roll(place)
  let #(note, x) = kit.word(quoted)
  let #(note, x) = case shr(quoted, 31) {
    0 -> #(note, x)
    _ -> {
      let #(more, x) = kit.word(x)
      #(note <> ", \"" <> more <> "\"", x)
    }
  }
  let x = kit.roll(x)
  #([city(shr(place, 30)), note, int.to_string(shr(x, 20))], x)
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(rows, _) = kit.many(seed, n, row)
  let text =
    gsv.from_lists([["city", "note", "amount"], ..rows], ",", gsv.Windows)
  let assert Ok(rows) = gsv.to_dicts(text, ",")
  let sums =
    list.fold(rows, dict.new(), fn(sums, row) {
      let assert Ok(city) = dict.get(row, "city")
      let assert Ok(note) = dict.get(row, "note")
      let assert Ok(amount) = dict.get(row, "amount") |> result.try(int.parse)
      use sum <- dict.upsert(sums, city)
      option.unwrap(sum, 0) + amount + string.length(note)
    })
  use total, number <- int.range(0, 4, 0)
  kit.fold(total, dict.get(sums, city(number)) |> result.unwrap(0))
}

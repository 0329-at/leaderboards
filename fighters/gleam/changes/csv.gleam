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
  let amount = kit.roll(x)
  let x = kit.roll(amount)
  let amount = case shr(x, 29) {
    0 -> "n/a"
    _ -> int.to_string(shr(amount, 20))
  }
  #([city(shr(place, 30)), note, amount], x)
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(rows, _) = kit.many(seed, n, row)
  let text =
    gsv.from_lists([["city", "note", "amount"], ..rows], ",", gsv.Windows)
  let assert Ok(rows) = gsv.to_dicts(text, ",")
  let #(sums, bad) =
    list.index_fold(rows, #(dict.new(), []), fn(state, row, i) {
      let #(sums, bad) = state
      let assert Ok(city) = dict.get(row, "city")
      let assert Ok(note) = dict.get(row, "note")
      case dict.get(row, "amount") |> result.try(int.parse) {
        Ok(amount) -> {
          let sums =
            dict.upsert(sums, city, fn(sum) {
              option.unwrap(sum, 0) + amount + string.length(note)
            })
          #(sums, bad)
        }
        Error(Nil) -> #(sums, [i + 1, ..bad])
      }
    })
  int.range(0, 4, 0, fn(total, number) {
    kit.fold(total, dict.get(sums, city(number)) |> result.unwrap(0))
  })
  |> list.fold_right(bad, _, kit.fold)
}

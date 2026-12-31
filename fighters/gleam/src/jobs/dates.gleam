import gleam/int
import gleam/list
import gleam/string
import gleam/time/duration
import gleam/time/timestamp
import jobs/kit

const day = 86_400

pub fn run(seed: Int, n: Int) -> Int {
  use total, x <- list.fold(kit.rolls(seed, n).0, 0)
  let days = x % 40_000
  let time = timestamp.from_unix_seconds(days * day)
  let text =
    timestamp.to_rfc3339(time, duration.seconds(0)) |> string.slice(0, 10)
  let assert True = timestamp.parse_rfc3339(text <> "T00:00:00Z") == Ok(time)
  let weekday = int.to_string({ days + 3 } % 7 + 1)
  kit.fold(total, kit.fnv(<<text:utf8, " ", weekday:utf8>>))
}

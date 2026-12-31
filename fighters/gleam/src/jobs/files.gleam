import gleam/list
import gleam/string
import jobs/kit
import simplifile

const path = "chore.txt"

pub fn run(seed: Int, n: Int) -> Int {
  let #(words, _) = kit.many(seed, n, kit.word)
  let text = string.join(words, "\n") <> "\n"
  let assert Ok(Nil) = simplifile.write(path, text)
  let assert Ok(text) = simplifile.read(path)
  let assert Ok(Nil) = simplifile.delete(path)
  use total, line <- list.fold(string.split(string.trim_end(text), "\n"), 0)
  kit.fold(total, kit.fnv(<<line:utf8>>))
}

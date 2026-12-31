import gleam/dynamic/decode.{type Decoder}
import gleam/int.{bitwise_shift_right as shr}
import gleam/json.{type Json}
import gleam/list
import gleam/string
import jobs/kit

type Person {
  Person(id: Int, name: String, score: Int, good: Bool, tags: List(String))
}

fn person(id: Int, x: Int) -> #(Person, Int) {
  let #(name, x) = kit.word(x)
  let score = kit.roll(x)
  let good = kit.roll(score)
  let x = kit.roll(good)
  let #(tags, x) = kit.many(x, shr(x, 30), kit.word)
  #(Person(id, name, shr(score, 12), shr(good, 31) == 1, tags), x)
}

fn encode(person: Person) -> Json {
  json.object([
    #("id", json.int(person.id)),
    #("name", json.string(person.name)),
    #("score", json.int(person.score)),
    #("good", json.bool(person.good)),
    #("tags", json.array(person.tags, json.string)),
  ])
}

fn decoder() -> Decoder(Person) {
  use id <- decode.field("id", decode.int)
  use name <- decode.field("name", decode.string)
  use score <- decode.field("score", decode.int)
  use good <- decode.field("good", decode.bool)
  use tags <- decode.field("tags", decode.list(decode.string))
  decode.success(Person(id:, name:, score:, good:, tags:))
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(people, _) =
    int.range(0, n, #([], seed), fn(made, id) {
      let #(person, x) = person(id, made.1)
      #([person, ..made.0], x)
    })
  let text = json.to_string(json.array(list.reverse(people), encode))
  let assert Ok(people) = json.parse(text, decode.list(decoder()))
  use total, person <- list.fold(people, 0)
  let total =
    total
    * 31
    + person.id
    + string.length(person.name)
    + list.length(person.tags)
  case person.good {
    True -> kit.wrap(total + person.score)
    False -> kit.wrap(total)
  }
}

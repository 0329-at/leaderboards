import std/json
import kit

type Person = object
  id: uint32
  name: string
  score: uint32
  good: bool
  tags: seq[string]

func person(dice: var Dice, id: uint32): Person =
  result = Person(id: id, name: dice.word, score: dice.roll shr 12, good: dice.roll shr 31 == 1)
  for _ in 1 .. dice.roll shr 30:
    result.tags.add dice.word

proc run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var people: seq[Person]
  for i in 0 ..< n:
    people.add dice.person i
  for person in parseJson($ %people).to(seq[Person]):
    result = fold(result, person.id + uint32(person.name.len + person.tags.len))
    if person.good:
      result += person.score

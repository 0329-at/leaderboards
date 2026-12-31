///|
#derive(ToJson, @json.FromJson)
priv struct Person {
  id : UInt32
  name : String
  score : UInt32
  good : Bool
  tags : Array[String]
}

///|
fn Person::new(d : Dice, id : UInt32) -> Person {
  let name = d.word()
  let score = d.roll() >> 12
  let good = d.roll() >> 31 == 1
  let tags = Array::makei((d.roll() >> 30).reinterpret_as_int(), _ => d.word())
  { id, name, score, good, tags, }
}

///|
pub fn json(seed : UInt32, n : UInt32) -> UInt32 raise {
  let d = Dice::{ x: seed, }
  let people = Array::makei(n.reinterpret_as_int(), i => {
    Person::new(d, i.reinterpret_as_uint())
  })
  let text = Json(people).stringify()
  let back : Array[Person] = @json.from_json(@json.parse(text))
  let mut total = 0U
  for p in back {
    let lengths = p.name.length() + p.tags.length()
    total = total * 31 + p.id + lengths.reinterpret_as_uint()
    if p.good {
      total += p.score
    }
  }
  total
}

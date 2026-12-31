require "json"
require "./kit"

record Person, id : UInt32, name : String, score : UInt32, good : Bool, tags : Array(String) do
  include JSON::Serializable
end

def json(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  people = Array.new(n) do |id|
    Person.new(id.to_u32, dice.word, dice.roll >> 12, dice.roll >> 31 == 1, Array.new(dice.roll >> 30) { dice.word })
  end
  fold(Array(Person).from_json(people.to_json).map do |person|
    person.id + person.name.size + person.tags.size + (person.good ? person.score : 0)
  end)
end

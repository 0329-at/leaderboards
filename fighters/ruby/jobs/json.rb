require 'json'
require_relative 'kit'

def people(dice, n)
  Array.new(n) do |id|
    {
      id:, name: dice.word, score: dice.roll >> 12, good: dice.roll >> 31 == 1,
      tags: Array.new(dice.roll >> 30) { dice.word }
    }
  end
end

def json(seed, n)
  text = JSON.generate(people(Dice.new(seed), n))
  JSON.parse(text, symbolize_names: true).reduce(0) do |total, person|
    person => { id:, name:, score:, good:, tags: }
    (total * 31 + id + name.size + tags.size + (good ? score : 0)) & MASK
  end
end

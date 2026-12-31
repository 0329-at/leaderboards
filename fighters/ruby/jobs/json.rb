require 'json'
require_relative 'kit'

def people(dice, n)
  Array.new(n) do |id|
    {
      id:, name: dice.word, score: dice.roll >> 12, good: dice.roll >> 31 == 1,
      tags: Array.new(dice.roll >> 30) { dice.word }
    } #: person
  end
end

def json(seed, n)
  text = JSON.generate(people(Dice.new(seed), n))
  parsed = JSON.parse(text, symbolize_names: true) #: Array[person]
  parsed.reduce(0) do |total, person|
    (total * 31 + person[:id] + person[:name].size + person[:tags].size + (person[:good] ? person[:score] : 0)) & MASK
  end
end

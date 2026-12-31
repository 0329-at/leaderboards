require_relative 'kit'

def words(seed, n)
  dice = Dice.new(seed.to_s)
  counts = Hash.new(0) #: Hash[String, Integer]
  n.times { counts[dice.word] += 1 }
  counts.sum { |word, count| fnv(word) * count * count } & MASK ^ counts.size
end

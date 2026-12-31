require_relative 'kit'

def words(seed, n)
  dice = Dice.new(seed)
  counts = Hash.new(0)
  n.times { counts[dice.word] += 1 }
  counts.sum { |word, count| fnv(word) * count * count } & MASK ^ counts.size
end

require_relative 'kit'

def words(seed, n)
  dice = Dice.new(seed)
  counts = Array.new(n) { dice.word }.tally
  counts.min_by(10) { |word, count| [-count, word] }.reduce(0) { |total, (word, count)| (total * 31 + fnv(word) + count) & MASK }
end

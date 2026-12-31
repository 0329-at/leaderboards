require "./kit"

def words(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  counts = Hash(String, Int32).new(0)
  n.times { counts[dice.word] += 1 }
  top = counts.to_a.sort_by { |word, count| {-count, word} }.first(10)
  fold(top.map { |word, count| fnv(word) &+ count })
end

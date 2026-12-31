require "./kit"

def words(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  counts = Hash(String, Int32).new(0)
  n.times { counts[dice.word] += 1 }
  counts.reduce(0_u32) { |total, (word, count)| total &+ fnv(word) &* count &* count } ^ counts.size
end

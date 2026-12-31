require "./kit"

def files(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  File.open("chore.txt", "w") { |file| n.times { file.puts dice.word } }
  total = fold(File.read_lines("chore.txt").map { |line| fnv(line) })
  File.delete("chore.txt")
  total
end

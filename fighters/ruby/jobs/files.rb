require_relative 'kit'

def files(seed, n)
  dice = Dice.new(seed)
  File.write('chore.txt', Array.new(n) { "#{dice.word}\n" }.join)
  total = File.foreach('chore.txt', chomp: true).reduce(0) { |sum, line| (sum * 31 + fnv(line)) & MASK }
  File.delete('chore.txt')
  total
end

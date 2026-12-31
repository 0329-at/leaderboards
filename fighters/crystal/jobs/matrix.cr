require "./kit"

def square(dice, n)
  Array.new(n) { Array.new(n) { ((dice.roll >> 8) % 1000).to_f } }
end

def matrix(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  a = square(dice, n)
  columns = square(dice, n).transpose
  total = 0_u32
  a.each do |row|
    columns.each do |column|
      cell = 0.0
      n.times { |k| cell += row[k] * column[k] }
      total = total &* 31 &+ cell.to_u64
    end
  end
  total
end

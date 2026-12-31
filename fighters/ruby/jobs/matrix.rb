require_relative 'kit'

def matrix(seed, n)
  dice = Dice.new(seed)
  a, b = Array.new(2) { Array.new(n) { Array.new(n) { ((dice.roll >> 8) % 1000).to_f } } }
  turned = b.transpose
  total = 0
  a.each do |row|
    turned.each do |column|
      cell = 0.0
      k = 0
      while k < n
        cell += row[k] * column[k]
        k += 1
      end
      total = (total * 31 + cell.to_i) & MASK
    end
  end
  total
end

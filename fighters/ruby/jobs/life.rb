require_relative 'kit'

def life_step(grid)
  size = grid.size
  grid.each_with_index.map do |row, y|
    above = grid[y - 1]
    below = grid[(y + 1) % size]
    Array.new(size) do |x|
      left = x - 1
      right = (x + 1) % size
      near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
      near == 3 || (near == 2 && row[x] == 1) ? 1 : 0
    end
  end
end

def life(seed, size, rounds)
  dice = Dice.new(seed)
  grid = Array.new(size) { Array.new(size) { (dice.roll >> 30).zero? ? 1 : 0 } }
  rounds.times { grid = life_step(grid) }
  grid.flatten.reduce(0) { |total, cell| (total * 31 + cell) & MASK }
end

require "./kit"

def step(grid)
  size = grid.size
  grid.map_with_index do |row, y|
    above = grid[y - 1]
    below = grid[(y + 1) % size]
    Array.new(size) do |x|
      left = x - 1
      right = (x + 1) % size
      near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
      near == 3 || near == 2 && row[x] == 1 ? 1 : 0
    end
  end
end

def life(seed : UInt32, size : UInt32, rounds : UInt32) : UInt32
  dice = Dice.new(seed)
  grid = Array.new(size) { Array.new(size) { dice.roll >> 30 == 0 ? 1 : 0 } }
  rounds.times { grid = step(grid) }
  fold(grid.flatten)
end

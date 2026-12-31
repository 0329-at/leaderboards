class Node
  def initialize(depth, x)
    @value = x
    return if depth.zero?

    x = (x * 1664525 + 1013904223) & MASK
    @left = Node.new(depth - 1, x)
    @right = Node.new(depth - 1, (x + 1) & MASK)
  end

  def sum
    left = @left
    right = @right
    left && right ? (((left.sum * 31) ^ right.sum) + @value) & MASK : @value
  end
end

def trees(seed, depth, rounds)
  kept = Node.new(depth, seed)
  total = 0
  rounds.times { |r| total = (total * 33 + Node.new(depth, (seed + r) & MASK).sum) & MASK }
  total ^ kept.sum
end

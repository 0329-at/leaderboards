require "./kit"

class Node
  @left : Node?
  @right : Node?

  def initialize(depth, @value : UInt32)
    return if depth == 0
    x = after(@value)
    @left = Node.new(depth - 1, x)
    @right = Node.new(depth - 1, x &+ 1)
  end

  def sum : UInt32
    if (left = @left) && (right = @right)
      (left.sum &* 31 ^ right.sum) &+ @value
    else
      @value
    end
  end
end

def trees(seed : UInt32, depth : UInt32, rounds : UInt32) : UInt32
  kept = Node.new(depth, seed)
  rounds.times.reduce(0_u32) { |total, r| total &* 33 &+ Node.new(depth, seed &+ r).sum } ^ kept.sum
end

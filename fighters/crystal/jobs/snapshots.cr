require "./kit"

# Trees never change: insert returns a new one and leaves the old one as it was.
class Tree
  getter key : UInt32, left : Tree?, right : Tree?

  def initialize(@key, @left = nil, @right = nil)
  end

  def insert(new : UInt32) : Tree
    if new < key
      Tree.new(key, left.try(&.insert(new)) || Tree.new(new), right)
    elsif new > key
      Tree.new(key, left, right.try(&.insert(new)) || Tree.new(new))
    else
      self
    end
  end
end

def snapshots(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  tree = nil
  versions = Array.new(n) do
    key = dice.roll >> 12
    tree = tree.try(&.insert(key)) || Tree.new(key)
  end
  fold(n.times.map do
    node = versions[dice.roll % n]
    key = dice.roll >> 12
    last = 0_u32
    while node && last != key
      last = node.key
      node = key < last ? node.left : node.right
    end
    last
  end)
end

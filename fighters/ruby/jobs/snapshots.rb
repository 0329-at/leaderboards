require_relative 'kit'

# Trees never change: insert returns a new one and leaves the old one as it was.
Tree = Data.define(:key, :left, :right) do
  # @implements Tree
  def insert(new)
    if new < key
      Tree.new(key, left&.insert(new) || Tree.new(new, nil, nil), right)
    elsif new > key
      Tree.new(key, left, right&.insert(new) || Tree.new(new, nil, nil))
    else
      self
    end
  end
end

def snapshots(seed, n)
  dice = Dice.new(seed)
  tree = nil #: Tree?
  versions = Array.new(n) do
    key = dice.roll >> 12
    tree = tree&.insert(key) || Tree.new(key, nil, nil)
  end
  total = 0
  n.times do
    # @type var node: Tree?
    node = versions[dice.roll % n]
    key = dice.roll >> 12
    last = 0
    while node && last != key
      last = node.key
      node = key < last ? node.left : node.right
    end
    total = (total * 31 + last) & MASK
  end
  total
end

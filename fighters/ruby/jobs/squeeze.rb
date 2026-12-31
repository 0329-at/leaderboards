require_relative 'kit'

Twig = Struct.new(:count, :id, :kids)

def plant(data)
  nodes = data.tally.map { |byte, count| Twig.new(count, byte, []) }
  made = 256
  while nodes.size > 1
    nodes.sort_by! { |node| [node.count, node.id] }
    kids = nodes.shift(2)
    nodes << Twig.new(kids.sum(&:count), made, kids)
    made += 1
  end
  nodes.first
end

def codes(node, bits = 0, size = 0, table = {})
  table[node.id] = [bits, size] if node.kids.empty?
  node.kids.each_with_index { |kid, bit| codes(kid, bits << 1 | bit, size + 1, table) }
  table
end

def pack(data, table)
  out = [] #: Array[Integer]
  hold = held = total = 0
  data.each do |byte|
    bits, size = table[byte]
    hold = hold << size | bits
    held += size
    total += size
    while held >= 8
      held -= 8
      out << (hold >> held)
      hold &= (1 << held) - 1
    end
  end
  out << (hold << 8 - held) if held.positive?
  [out, total]
end

def unpack(packed, total, tree)
  out = [] #: Array[Integer]
  node = tree
  total.times do |i|
    node = node.kids[packed[i >> 3][7 - (i & 7)]]
    next unless node.kids.empty?

    out << node.id
    node = tree
  end
  out
end

def squeeze(seed, n)
  dice = Dice.new(seed)
  data = Array.new(n) { (dice.roll & dice.roll) >> 28 }
  tree = plant(data)
  packed, total = pack(data, codes(tree))
  unpack(packed, total, tree) == data ? fnv(packed.pack('C*')) ^ total : 0
end

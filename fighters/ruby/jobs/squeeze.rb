require_relative 'kit'

Twig = Struct.new(:count, :id, :left, :right)

def plant(data)
  nodes = data.tally.map { |byte, count| Twig.new(count, byte) }
  made = 256
  while nodes.size > 1
    nodes.sort_by! { |node| [-node.count, -node.id] }
    left = nodes.pop
    right = nodes.pop
    nodes << Twig.new(left.count + right.count, made, left, right)
    made += 1
  end
  nodes.first
end

def codes(node, bits = 0, size = 0, table = {})
  if node.left
    codes(node.left, bits << 1, size + 1, table)
    codes(node.right, bits << 1 | 1, size + 1, table)
  else
    table[node.id] = [bits, size]
  end
  table
end

def pack(data, table)
  out = []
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
  out = []
  node = tree
  total.times do |i|
    node = packed[i >> 3][7 - (i & 7)] == 1 ? node.right : node.left
    next if node.left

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

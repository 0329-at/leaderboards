require "./kit"

class Twig
  getter count : Int32, id : Int32, kids : {Twig, Twig}?

  def initialize(@count, @id, @kids = nil)
  end
end

record Code, bits = 0_u32, size = 0 do
  def add(bit)
    Code.new(bits << 1 | bit, size + 1)
  end
end

def plant(data)
  twigs = data.tally.map { |byte, count| Twig.new(count, byte.to_i) }
  (256..).each do |id|
    return twigs.first if twigs.size == 1
    twigs.sort_by! { |twig| {twig.count, twig.id} }
    a, b = twigs.shift(2)
    twigs << Twig.new(a.count + b.count, id, {a, b})
  end
end

def codes(twig, table, code = Code.new)
  if kids = twig.kids
    kids.each_with_index { |kid, bit| codes(kid, table, code.add(bit)) }
  else
    table[twig.id] = code
  end
end

def pack(data, table)
  hold = 0_u32
  held = total = 0
  packed = IO::Memory.new
  data.each do |byte|
    code = table[byte]
    hold = hold << code.size | code.bits
    held += code.size
    total += code.size
    while held >= 8
      held -= 8
      packed.write_byte (hold >> held).to_u8!
    end
  end
  packed.write_byte (hold << 8 - held).to_u8! if held > 0
  {packed.to_slice, total}
end

def unpack(packed, total, tree)
  data = IO::Memory.new
  twig = tree
  total.times do |i|
    if kids = twig.kids
      twig = kids[packed[i >> 3].bit(7 - (i & 7))]
    end
    unless twig.kids
      data.write_byte twig.id.to_u8
      twig = tree
    end
  end
  data.to_slice
end

def squeeze(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  data = Bytes.new(n.to_i) { ((dice.roll & dice.roll) >> 28).to_u8 }
  tree = plant(data)
  table = Array.new(256, Code.new)
  codes(tree, table)
  packed, total = pack(data, table)
  unpack(packed, total, tree) == data ? fnv(packed) ^ total : 0_u32
end

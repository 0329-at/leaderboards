///|
priv enum Twig {
  Leaf(Byte)
  Fork(Twig, Twig)
}

///|
fn huffman(data : Bytes) -> Twig {
  let counts = FixedArray::make(256, 0U)
  for b in data {
    counts[b.to_int()] += 1
  }
  let open = []
  for id, count in counts {
    if count > 0 {
      open.push((count, id, Twig::Leaf(id.to_byte())))
    }
  }
  for id = 256; open.length() > 1; id = id + 1 {
    open.sort_by((a, b) => (b.0, b.1).compare((a.0, a.1)))
    guard! open.pop() is Some((n, _, left)) && open.pop() is Some((m, _, right))
    open.push((n + m, id, Fork(left, right)))
  }
  open[0].2
}

///|
priv struct Code {
  bits : UInt32
  size : Int32
}

///|
fn Twig::codes(self : Twig, code : Code, table : FixedArray[Code]) -> Unit {
  match self {
    Leaf(id) => table[id.to_int()] = code
    Fork(left, right) => {
      left.codes({ bits: code.bits << 1, size: code.size + 1, }, table)
      right.codes({ bits: (code.bits << 1) | 1, size: code.size + 1, }, table)
    }
  }
}

///|
fn pack(data : Bytes, table : FixedArray[Code]) -> (Bytes, Int32) {
  let out = []
  let mut hold = 0U
  let mut held = 0
  let mut total = 0
  for b in data {
    let code = table[b.to_int()]
    hold = (hold << code.size) | code.bits
    held += code.size
    total += code.size
    while held >= 8 {
      held -= 8
      out.push((hold >> held).to_byte())
    }
  }
  if held > 0 {
    out.push((hold << (8 - held)).to_byte())
  }
  (Bytes::from_array(out), total)
}

///|
fn unpack(packed : Bytes, total : Int32, tree : Twig) -> Bytes {
  let out = []
  let mut at = tree
  for i in 0..<total {
    if at is Fork(left, right) {
      let bit = (packed[i >> 3].to_uint() >> (7 - (i & 7))) & 1
      at = if bit == 1 { right } else { left }
    }
    if at is Leaf(id) {
      out.push(id)
      at = tree
    }
  }
  Bytes::from_array(out)
}

///|
pub fn squeeze(seed : UInt32, n : UInt32) -> UInt32 raise {
  let d = Dice::{ x: seed, }
  let data = Bytes::makei(n.reinterpret_as_int(), _ => {
    let x = d.roll()
    ((x & d.roll()) >> 28).to_byte()
  })
  let tree = huffman(data)
  let table = FixedArray::make(256, Code::{ bits: 0, size: 0, })
  tree.codes({ bits: 0, size: 0, }, table)
  let (packed, total) = pack(data, table)
  guard unpack(packed, total, tree) == data else { fail("not the same bytes") }
  fnv(packed) ^ total.reinterpret_as_uint()
}

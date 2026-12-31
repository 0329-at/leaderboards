module jobs

import datatypes

struct Twig {
	count u32
	id    u32
	kids  []Twig
}

fn (a Twig) < (b Twig) bool {
	return a.count < b.count || (a.count == b.count && a.id < b.id)
}

fn huffman(data []u8) !Twig {
	mut counts := [256]u32{}
	for b in data {
		counts[b]++
	}
	mut open := datatypes.MinHeap[Twig]{}
	for id, count in counts {
		if count > 0 {
			open.insert(Twig{
				count: count
				id:    u32(id)
			})
		}
	}
	for id := u32(256); open.len() > 1; id++ {
		left, right := open.pop()!, open.pop()!
		open.insert(Twig{left.count + right.count, id, [left, right]})
	}
	return open.pop()
}

struct Code {
	bits u32
	size u32
}

fn (t &Twig) codes(c Code, mut table [256]Code) {
	if t.kids.len == 0 {
		table[t.id] = c
	}
	for bit, kid in t.kids {
		kid.codes(Code{c.bits << 1 | u32(bit), c.size + 1}, mut table)
	}
}

fn pack(data []u8, table [256]Code) ([]u8, u32) {
	mut out := []u8{}
	mut total, mut hold, mut held := u32(0), u32(0), u32(0)
	for b in data {
		c := table[b]
		hold = hold << c.size | c.bits
		held += c.size
		total += c.size
		for held >= 8 {
			held -= 8
			out << u8(hold >> held)
		}
	}
	if held > 0 {
		out << u8(hold << (8 - held))
	}
	return out, total
}

fn unpack(packed []u8, total u32, tree Twig) []u8 {
	mut out := []u8{}
	mut at := tree
	for i in 0 .. total {
		at = at.kids[packed[i >> 3] >> (7 - i & 7) & 1]
		if at.kids.len == 0 {
			out << u8(at.id)
			at = tree
		}
	}
	return out
}

fn squeeze(seed u32, n u32) !u32 {
	mut d := Dice{seed}
	mut data := []u8{}
	for _ in 0 .. n {
		first := d.roll()
		data << u8(first & d.roll() >> 28)
	}
	tree := huffman(data)!
	mut table := [256]Code{}
	tree.codes(Code{}, mut table)
	packed, total := pack(data, table)
	if unpack(packed, total, tree) != data {
		return error('unpacked something else')
	}
	return fnv(packed) ^ total
}

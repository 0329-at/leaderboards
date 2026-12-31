module jobs

struct Node {
	value u32
	left  ?&Node
	right ?&Node
}

fn plant(depth u32, x u32) &Node {
	if depth == 0 {
		return &Node{
			value: x
		}
	}
	return &Node{x, plant(depth - 1, next(x)), plant(depth - 1, next(x) + 1)}
}

fn (n &Node) sum() u32 {
	left := n.left or { return n.value }
	right := n.right or { return n.value }
	return (left.sum() * 31 ^ right.sum()) + n.value
}

fn trees(seed u32, depth u32, rounds u32) u32 {
	kept := plant(depth, seed)
	mut total := u32(0)
	for r in 0 .. rounds {
		total = total * 33 + plant(depth, seed + r).sum()
	}
	return total ^ kept.sum()
}

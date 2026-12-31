package jobs

type node struct {
	left, right *node
	value       uint32
}

func plant(depth, x uint32) *node {
	if depth == 0 {
		return &node{value: x}
	}
	return &node{plant(depth-1, next(x)), plant(depth-1, next(x)+1), x}
}

func (n *node) sum() uint32 {
	if n.left == nil {
		return n.value
	}
	return (n.left.sum()*31 ^ n.right.sum()) + n.value
}

func trees(seed, depth, rounds uint32) uint32 {
	kept := plant(depth, seed)
	var total uint32
	for r := range rounds {
		total = total*33 + plant(depth, seed+r).sum()
	}
	return total ^ kept.sum()
}

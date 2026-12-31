package jobs

Node :: struct {
	left, right: ^Node,
	value:       u32,
}

plant :: proc(depth, x: u32) -> ^Node {
	node := new(Node)
	node.value = x
	if depth > 0 {
		node.left = plant(depth - 1, next(x))
		node.right = plant(depth - 1, next(x) + 1)
	}
	return node
}

sum :: proc(node: ^Node) -> u32 {
	if node.left == nil {
		return node.value
	}
	return (sum(node.left) * 31 ~ sum(node.right)) + node.value
}

fell :: proc(node: ^Node) {
	if node != nil {
		fell(node.left)
		fell(node.right)
		free(node)
	}
}

run_trees :: proc(seed, depth, rounds: u32) -> (total: u32) {
	kept := plant(depth, seed)
	defer fell(kept)
	for r in 0 ..< rounds {
		tree := plant(depth, seed + r)
		defer fell(tree)
		total = total * 33 + sum(tree)
	}
	return total ~ sum(kept)
}

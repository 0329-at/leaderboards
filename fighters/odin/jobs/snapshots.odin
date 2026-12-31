package jobs

Version :: struct {
	key:         u32,
	left, right: ^Version,
}

// Returns a new tree and leaves the old one as it was. They share nodes, so main frees them all at once.
insert :: proc(old: ^Version, key: u32) -> ^Version {
	if old != nil && old.key == key {
		return old
	}
	node := new_clone(old^ if old != nil else Version{key = key}, context.temp_allocator)
	if key < node.key {
		node.left = insert(node.left, key)
	} else if key > node.key {
		node.right = insert(node.right, key)
	}
	return node
}

run_snapshots :: proc(seed, n, _: u32) -> (total: u32) {
	d := Dice{seed}
	versions := make([]^Version, n)
	defer delete(versions)
	tree: ^Version
	for &version in versions {
		tree = insert(tree, roll(&d) >> 12)
		version = tree
	}
	for _ in 0 ..< n {
		at := versions[roll(&d) % n]
		key, last := roll(&d) >> 12, u32(0)
		for at != nil && last != key {
			last = at.key
			at = at.left if key < last else at.right
		}
		total = total * 31 + last
	}
	return
}

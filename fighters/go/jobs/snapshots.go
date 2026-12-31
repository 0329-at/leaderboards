package jobs

type version struct {
	key         uint32
	left, right *version
}

// insert returns a new tree and leaves the old one as it was.
func (v *version) insert(key uint32) *version {
	switch {
	case v == nil:
		return &version{key: key}
	case key < v.key:
		return &version{v.key, v.left.insert(key), v.right}
	case key > v.key:
		return &version{v.key, v.left, v.right.insert(key)}
	}
	return v
}

func snapshots(seed, n uint32) uint32 {
	d := dice{seed}
	versions := make([]*version, n)
	var tree *version
	for i := range versions {
		tree = tree.insert(d.roll() >> 12)
		versions[i] = tree
	}
	var total uint32
	for range n {
		at := versions[d.roll()%n]
		key, last := d.roll()>>12, uint32(0)
		for at != nil && last != key {
			last = at.key
			if key < last {
				at = at.left
			} else {
				at = at.right
			}
		}
		total = total*31 + last
	}
	return total
}

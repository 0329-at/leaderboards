module jobs

struct Version {
	key   u32
	left  ?&Version
	right ?&Version
}

// insert returns a new tree and leaves the old one as it was.
fn insert(tree ?&Version, key u32) &Version {
	v := tree or {
		return &Version{
			key: key
		}
	}
	return match true {
		key < v.key { &Version{v.key, insert(v.left, key), v.right} }
		key > v.key { &Version{v.key, v.left, insert(v.right, key)} }
		else { v }
	}
}

fn snapshots(seed u32, n u32) u32 {
	mut d := Dice{seed}
	mut versions := []&Version{cap: int(n)}
	mut tree := ?&Version(none)
	for _ in 0 .. n {
		v := insert(tree, d.roll() >> 12)
		versions << v
		tree = v
	}
	mut total := u32(0)
	for _ in 0 .. n {
		mut at := ?&Version(versions[d.roll() % n])
		key := d.roll() >> 12
		mut last := u32(0)
		for last != key {
			v := at or { break }
			last = v.key
			at = if key < last { v.left } else { v.right }
		}
		total = total * 31 + last
	}
	return total
}

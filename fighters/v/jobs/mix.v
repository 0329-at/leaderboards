module jobs

fn mix(seed u32, steps u32) u32 {
	mut x := seed
	for i in 0 .. steps {
		x = (x ^ (x >> 13)) * 1597334677
		x = (x ^ (x >> 15)) + (i ^ 2654435761)
	}
	return x
}

module jobs

fn sieve(seed u32, n u32) u32 {
	top := int(n + seed % 1000)
	mut crossed := []bool{len: top + 1}
	mut total := u32(0)
	for i in 2 .. top + 1 {
		if crossed[i] {
			continue
		}
		total = total * 31 + u32(i)
		for k := i * i; k <= top; k += i {
			crossed[k] = true
		}
	}
	return total
}

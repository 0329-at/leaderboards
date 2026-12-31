package jobs

run_sieve :: proc(seed, n, _: u32) -> (total: u32) {
	top := int(n + seed % 1000)
	crossed := make([]bool, top + 1)
	defer delete(crossed)
	for i in 2 ..= top {
		if crossed[i] {
			continue
		}
		total = total * 31 + u32(i)
		for k := i * i; k <= top; k += i {
			crossed[k] = true
		}
	}
	return
}

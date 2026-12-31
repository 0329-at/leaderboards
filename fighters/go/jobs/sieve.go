package jobs

func sieve(seed, n uint32) uint32 {
	top := int(n + seed%1000)
	crossed := make([]bool, top+1)
	var total uint32
	for i := 2; i <= top; i++ {
		if crossed[i] {
			continue
		}
		total = total*31 + uint32(i)
		for k := i * i; k <= top; k += i {
			crossed[k] = true
		}
	}
	return total
}

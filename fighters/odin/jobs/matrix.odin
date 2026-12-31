package jobs

square :: proc(d: ^Dice, n: int) -> []f64 {
	cells := make([]f64, n * n)
	for &cell in cells {
		cell = f64(roll(d) >> 8 % 1000)
	}
	return cells
}

run_matrix :: proc(seed, size, _: u32) -> (total: u32) {
	d, n := Dice{seed}, int(size)
	a, b, turned := square(&d, n), square(&d, n), make([]f64, n * n)
	defer {
		delete(a)
		delete(b)
		delete(turned)
	}
	for v, i in b {
		turned[i % n * n + i / n] = v
	}
	for i in 0 ..< n {
		row := a[i * n:][:n]
		for j in 0 ..< n {
			column := turned[j * n:][:n]
			cell: f64
			for v, k in row {
				cell += v * column[k]
			}
			total = total * 31 + u32(cell)
		}
	}
	return
}

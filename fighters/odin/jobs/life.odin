package jobs

step :: proc(grid, out: []u8, size: int) {
	for y in 0 ..< size {
		above := grid[(y + size - 1) % size * size:][:size]
		row := grid[y * size:][:size]
		below := grid[(y + 1) % size * size:][:size]
		for x in 0 ..< size {
			left, right := (x + size - 1) % size, (x + 1) % size
			near := above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
			out[y * size + x] = u8(near == 3 || near == 2 && row[x] == 1)
		}
	}
}

run_life :: proc(seed, size, rounds: u32) -> (total: u32) {
	d := Dice{seed}
	grid, out := make([]u8, size * size), make([]u8, size * size)
	defer {
		delete(grid)
		delete(out)
	}
	for &cell in grid {
		cell = u8(roll(&d) >> 30 == 0)
	}
	for _ in 0 ..< rounds {
		step(grid, out, int(size))
		grid, out = out, grid
	}
	for cell in grid {
		total = total * 31 + u32(cell)
	}
	return
}

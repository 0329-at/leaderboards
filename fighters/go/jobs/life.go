package jobs

func step(grid [][]uint8) [][]uint8 {
	size := len(grid)
	out := make([][]uint8, size)
	for y, row := range grid {
		above, below := grid[(y+size-1)%size], grid[(y+1)%size]
		line := make([]uint8, size)
		for x := range line {
			left, right := (x+size-1)%size, (x+1)%size
			near := above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
			if near == 3 || near == 2 && row[x] == 1 {
				line[x] = 1
			}
		}
		out[y] = line
	}
	return out
}

func life(seed, size, rounds uint32) uint32 {
	d := dice{seed}
	grid := make([][]uint8, size)
	for y := range grid {
		grid[y] = make([]uint8, size)
		for x := range grid[y] {
			if d.roll()>>30 == 0 {
				grid[y][x] = 1
			}
		}
	}
	for range rounds {
		grid = step(grid)
	}
	var total uint32
	for _, row := range grid {
		for _, cell := range row {
			total = total*31 + uint32(cell)
		}
	}
	return total
}

module jobs

fn step(grid [][]u8) [][]u8 {
	size := grid.len
	mut out := [][]u8{cap: size}
	for y, row in grid {
		above, below := grid[(y + size - 1) % size], grid[(y + 1) % size]
		mut line := []u8{len: size}
		for x, cell in row {
			left, right := (x + size - 1) % size, (x + 1) % size
			near := above[left] + above[x] + above[right] + row[left] + row[right] + below[left] +
				below[x] + below[right]
			line[x] = u8(near == 3 || (near == 2 && cell == 1))
		}
		out << line
	}
	return out
}

fn life(seed u32, size u32, rounds u32) u32 {
	mut d := Dice{seed}
	n := int(size)
	mut grid := [][]u8{len: n, init: []u8{len: n, init: u8(d.roll() >> 30 == 0)}}
	for _ in 0 .. rounds {
		grid = step(grid)
	}
	mut total := u32(0)
	for row in grid {
		for cell in row {
			total = total * 31 + cell
		}
	}
	return total
}

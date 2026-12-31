module jobs

fn (mut d Dice) square(n u32) [][]f64 {
	return [][]f64{len: int(n), init: []f64{len: int(n), init: f64((d.roll() >> 8) % 1000)}}
}

fn matrix(seed u32, n u32) u32 {
	mut d := Dice{seed}
	a, b := d.square(n), d.square(n)
	mut turned := [][]f64{len: b.len, init: []f64{len: b.len}}
	for i, row in b {
		for j, v in row {
			turned[j][i] = v
		}
	}
	mut total := u32(0)
	for row in a {
		for column in turned {
			mut cell := 0.0
			for k, v in row {
				cell += v * column[k]
			}
			total = total * 31 + u32(cell)
		}
	}
	return total
}

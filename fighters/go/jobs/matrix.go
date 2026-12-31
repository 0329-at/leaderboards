package jobs

func square(d *dice, n uint32) [][]float64 {
	rows := make([][]float64, n)
	for i := range rows {
		rows[i] = make([]float64, n)
		for j := range rows[i] {
			rows[i][j] = float64((d.roll() >> 8) % 1000)
		}
	}
	return rows
}

func matrix(seed, n uint32) uint32 {
	d := &dice{seed}
	a, b := square(d, n), square(d, n)
	turned := make([][]float64, n)
	for j := range turned {
		turned[j] = make([]float64, n)
		for i := range b {
			turned[j][i] = b[i][j]
		}
	}
	var total uint32
	for _, row := range a {
		for _, column := range turned {
			cell := 0.0
			for k, v := range row {
				cell += v * column[k]
			}
			total = total*31 + uint32(cell)
		}
	}
	return total
}

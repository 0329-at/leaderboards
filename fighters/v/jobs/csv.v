module jobs

import encoding.csv

const cities = ['cairo', 'lima', 'oslo', 'tokyo']

struct Row {
	city   string
	note   string
	amount int
}

fn rows(seed u32, n u32) !string {
	mut d := Dice{seed}
	mut out := csv.new_writer()
	out.write(['city', 'note', 'amount'])!
	for _ in 0 .. n {
		city := cities[d.roll() >> 30]
		quoted := d.roll() >> 31 == 1
		mut note := d.word()
		if quoted {
			note += ', "${d.word()}"'
		}
		out.write([city, note, '${d.roll() >> 20}'])!
	}
	return out.str()
}

fn csvs(seed u32, n u32) !u32 {
	mut sums := map[string]int{}
	for row in csv.decode[Row](rows(seed, n)!) {
		sums[row.city] += row.amount + row.note.len
	}
	mut total := u32(0)
	for city in cities {
		total = total * 31 + u32(sums[city])
	}
	return total
}

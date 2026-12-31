module jobs

import encoding.csv

const cities = ['cairo', 'lima', 'oslo', 'tokyo']

struct Row {
	city   string
	note   string
	amount string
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
		amount := d.roll() >> 20
		out.write([city, note, if d.roll() >> 29 == 0 { 'n/a' } else { '${amount}' }])!
	}
	return out.str()
}

fn csvs(seed u32, n u32) !u32 {
	mut sums := map[string]int{}
	mut bad := []int{}
	for i, row in csv.decode[Row](rows(seed, n)!) {
		if row.amount == 'n/a' {
			bad << i + 1
			continue
		}
		sums[row.city] += row.amount.int() + row.note.len
	}
	mut total := u32(0)
	for city in cities {
		total = total * 31 + u32(sums[city])
	}
	for number in bad {
		total = total * 31 + u32(number)
	}
	return total
}

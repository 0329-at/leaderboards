module jobs

import time

fn dates(seed u32, n u32) !u32 {
	mut d := Dice{seed}
	mut total := u32(0)
	for _ in 0 .. n {
		day := time.unix(d.roll() % 40000 * 86400)
		text := day.ymmdd()
		if time.parse_iso8601(text)! != day {
			return error('${text} is another day')
		}
		total = total * 31 + fnv('${text} ${day.day_of_week()}')
	}
	return total
}

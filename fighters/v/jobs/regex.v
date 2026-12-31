module jobs

import regex.pcre

fn letter(seed u32, n u32) string {
	mut d := Dice{seed}
	mut pieces := []string{}
	for _ in 0 .. n {
		kind := d.roll() >> 30
		mut piece := d.word()
		if kind in [0, 2] {
			piece += '${d.roll() >> 20 & 255}'
		}
		if kind < 3 {
			piece += '@${d.word()}.'
			piece += if kind == 2 { 'xyz' } else { ['com', 'org', 'net'][d.roll() % 3] }
		}
		pieces << piece
	}
	return pieces.join(' ')
}

fn regex(seed u32, n u32) !u32 {
	pattern := pcre.compile(r'[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)')!
	mut total := u32(0)
	for found in pattern.find_all(letter(seed, n)) {
		total = total * 31 + u32(found.end)
	}
	return total
}

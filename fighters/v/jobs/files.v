module jobs

import os

const path = 'chore.txt'

fn files(seed u32, n u32) !u32 {
	mut d := Dice{seed}
	os.write_lines(path, []string{len: int(n), init: d.word()})!
	mut total := u32(0)
	for line in os.read_lines(path)! {
		total = total * 31 + fnv(line)
	}
	os.rm(path)!
	return total
}

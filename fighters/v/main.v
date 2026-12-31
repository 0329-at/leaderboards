module main

import os
import jobs

fn main() {
	for {
		line := os.input_opt('') or { break }
		words := line.fields()
		sizes := words[1..].map(it.u32())
		answer := jobs.run(words[0], sizes[0], sizes[1], sizes[2] or { 0 }) or { exit(2) }
		println('${answer:08x}')
	}
}

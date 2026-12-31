package jobs

import "core:fmt"
import "core:strings"
import "core:text/regex"

letter :: proc(d: ^Dice, n: u32) -> string {
	out: strings.Builder
	for i in 0 ..< n {
		if i > 0 {
			strings.write_byte(&out, ' ')
		}
		kind := roll(d) >> 30
		strings.write_string(&out, word(d))
		if kind == 0 || kind == 2 {
			fmt.sbprint(&out, roll(d) >> 20 & 255)
		}
		if kind < 3 {
			ends := [3]string{"com", "org", "net"}
			fmt.sbprintf(&out, "@%s.%s", word(d), "xyz" if kind == 2 else ends[roll(d) % 3])
		}
	}
	return strings.to_string(out)
}

run_regex :: proc(seed, n, _: u32) -> (total: u32) {
	text := letter(&Dice{seed}, n)
	defer delete(text)
	matches, err := regex.create_iterator(text, `[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)`)
	assert(err == nil)
	defer regex.destroy(matches)
	for match in regex.match(&matches) {
		total = total * 31 + u32(match.pos[0][1])
	}
	return
}

package jobs

import "core:fmt"
import "core:os"
import "core:strings"

run_files :: proc(seed, n, _: u32) -> (total: u32) {
	PATH :: "chore.txt"
	d := Dice{seed}
	out: strings.Builder
	defer strings.builder_destroy(&out)
	for _ in 0 ..< n {
		fmt.sbprintln(&out, word(&d))
	}
	assert(os.write_entire_file(PATH, strings.to_string(out)) == nil)
	defer os.remove(PATH)
	data, err := os.read_entire_file(PATH, context.allocator)
	assert(err == nil)
	defer delete(data)
	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		total = total * 31 + fnv(line)
	}
	return
}

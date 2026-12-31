package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

import "jobs"

main :: proc() {
	lines: bufio.Scanner
	bufio.scanner_init(&lines, os.to_stream(os.stdin))
	defer bufio.scanner_destroy(&lines)
	for bufio.scan(&lines) {
		line := bufio.scanner_text(&lines)
		name, _ := strings.fields_iterator(&line)
		n: [3]u32
		for &number in n {
			text := strings.fields_iterator(&line) or_break
			value, _ := strconv.parse_uint(text, 10)
			number = u32(value)
		}
		job, known := jobs.find(name)
		if !known {
			os.exit(2)
		}
		fmt.printfln("%08x", job.run(n[0], n[1], n[2]))
		free_all(context.temp_allocator)
	}
}

package jobs

import "core:encoding/csv"
import "core:fmt"
import "core:strconv"
import "core:strings"

CITIES := [4]string{"cairo", "lima", "oslo", "tokyo"}

table :: proc(d: ^Dice, n: u32) -> string {
	text: strings.Builder
	out: csv.Writer
	csv.writer_init(&out, strings.to_writer(&text))
	csv.write(&out, {"city", "note", "amount"})
	for _ in 0 ..< n {
		city := CITIES[roll(d) >> 30]
		quoted := roll(d) >> 31 == 1
		note := word(d)
		if quoted {
			note = fmt.tprintf(`%s, "%s"`, note, word(d))
		}
		amount := fmt.tprint(roll(d) >> 20)
		if roll(d) >> 29 == 0 {
			amount = "n/a"
		}
		csv.write(&out, {city, note, amount})
	}
	return strings.to_string(text)
}

run_csv :: proc(seed, n, _: u32) -> (total: u32) {
	text := table(&Dice{seed}, n)
	defer delete(text)
	rows, err := csv.read_all_from_string(text, context.temp_allocator)
	assert(err == nil)
	sums: map[string]int
	defer delete(sums)
	bad: [dynamic]int
	defer delete(bad)
	for row, i in rows[1:] {
		amount, ok := strconv.parse_int(row[2], 10)
		if !ok {
			append(&bad, i + 1)
			continue
		}
		sums[row[0]] += amount + len(row[1])
	}
	for city in CITIES {
		total = total * 31 + u32(sums[city])
	}
	for number in bad {
		total = total * 31 + u32(number)
	}
	return
}

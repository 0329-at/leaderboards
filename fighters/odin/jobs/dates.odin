package jobs

import "core:fmt"
import "core:time"

run_dates :: proc(seed, n, _: u32) -> (total: u32) {
	d := Dice{seed}
	for _ in 0 ..< n {
		day := time.unix(i64(roll(&d) % 40000) * 86400, 0)
		letters: [time.MIN_YYYY_DATE_LEN]u8
		text := time.to_string_yyyy_mm_dd(day, letters[:])
		back, read := time.iso8601_to_time_utc(fmt.tprintf("%sT00:00:00Z", text))
		if read == 0 || back != day {
			return 0
		}
		total = total * 31 + fnv(fmt.tprintf("%s %d", text, (int(time.weekday(day)) + 6) % 7 + 1))
	}
	return
}

// One file per program, and what they share.
//
// Small things that live until the answer is out come from context.temp_allocator. main frees it after every answer.
package jobs

import "core:hash"

Job :: struct {
	name: string,
	run:  proc(seed, a, b: u32) -> u32,
}

// Jobs with one size ignore the second.
@(rodata)
all := []Job {
	{"base64", run_base64},
	{"bigint", run_bigint},
	{"csv", run_csv},
	{"dates", run_dates},
	{"digest", run_digest},
	{"files", run_files},
	{"json", run_json},
	{"life", run_life},
	{"lru", run_lru},
	{"markdown", run_markdown},
	{"matrix", run_matrix},
	{"mix", run_mix},
	{"nbody", run_nbody},
	{"parse", run_parse},
	{"regex", run_regex},
	{"route", run_route},
	{"shapes", run_shapes},
	{"sieve", run_sieve},
	{"snapshots", run_snapshots},
	{"sort", run_sort},
	{"squeeze", run_squeeze},
	{"trees", run_trees},
	{"vm", run_vm},
	{"words", run_words},
}

find :: proc(name: string) -> (Job, bool) {
	for job in all {
		if job.name == name {
			return job, true
		}
	}
	return {}, false
}

Dice :: struct {
	x: u32,
}

next :: proc(x: u32) -> u32 {
	return x * 1664525 + 1013904223
}

roll :: proc(d: ^Dice) -> u32 {
	d.x = next(d.x)
	return d.x
}

word :: proc(d: ^Dice) -> string {
	letters := make([]u8, 3 + roll(d) >> 30, context.temp_allocator)
	for &letter in letters {
		letter = 'a' + u8(roll(d) >> 24 & 15)
	}
	return string(letters)
}

fnv :: proc(text: string) -> u32 {
	return hash.fnv32a(transmute([]u8)text)
}

package jobs

import "core:encoding/json"

Person :: struct {
	id:    u32,
	name:  string,
	score: u32,
	good:  bool,
	tags:  []string,
}

run_json :: proc(seed, n, _: u32) -> (total: u32) {
	context.allocator = context.temp_allocator
	d := Dice{seed}
	people := make([]Person, n)
	for &p, id in people {
		p = {u32(id), word(&d), roll(&d) >> 12, roll(&d) >> 31 == 1, make([]string, roll(&d) >> 30)}
		for &tag in p.tags {
			tag = word(&d)
		}
	}
	text, problem := json.marshal(people)
	assert(problem == nil)
	back: []Person
	assert(json.unmarshal(text, &back) == nil)
	for p in back {
		total = total * 31 + p.id + u32(len(p.name) + len(p.tags))
		if p.good {
			total += p.score
		}
	}
	return
}

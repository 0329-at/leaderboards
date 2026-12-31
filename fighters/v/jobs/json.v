module jobs

import json2

struct Person {
	id    u32
	name  string
	score u32
	good  bool
	tags  []string
}

fn (mut d Dice) person(id u32) Person {
	name := d.word()
	score := d.roll() >> 12
	good := d.roll() >> 31 == 1
	tags := []string{len: int(d.roll() >> 30), init: d.word()}
	return Person{id, name, score, good, tags}
}

fn jsons(seed u32, n u32) !u32 {
	mut d := Dice{seed}
	text := json2.encode([]Person{len: int(n), init: d.person(u32(index))})
	mut total := u32(0)
	for p in json2.decode[[]Person](text)! {
		total = total * 31 + p.id + u32(p.name.len + p.tags.len)
		if p.good {
			total += p.score
		}
	}
	return total
}

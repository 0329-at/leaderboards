module jobs

import datatypes

struct Road {
	to   u32
	cost u32
}

struct Stop {
	far u32
	at  u32
}

fn (a Stop) < (b Stop) bool {
	return a.far < b.far
}

fn route(seed u32, n u32) !u32 {
	mut d := Dice{seed}
	mut roads := [][]Road{}
	for i in 0 .. n {
		mut out := [Road{(i + 1) % n, 200}]
		for _ in 0 .. 4 {
			to := d.roll() % n
			out << Road{to, 1 + d.roll() >> 24}
		}
		roads << out
	}
	mut best := []u32{len: int(n), init: max_u32}
	best[0] = 0
	mut queue := datatypes.MinHeap[Stop]{}
	queue.insert(Stop{0, 0})
	for queue.len() > 0 {
		s := queue.pop()!
		if s.far > best[s.at] {
			continue
		}
		for r in roads[s.at] {
			far := s.far + r.cost
			if far < best[r.to] {
				best[r.to] = far
				queue.insert(Stop{far, r.to})
			}
		}
	}
	mut total := u32(0)
	for far in best {
		total = total * 31 + far
	}
	return total
}

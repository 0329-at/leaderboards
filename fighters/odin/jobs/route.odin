package jobs

import pq "core:container/priority_queue"
import "core:slice"

Road :: struct {
	to, cost: u32,
}

Stop :: struct {
	far, at: u32,
}

run_route :: proc(seed, n, _: u32) -> (total: u32) {
	d := Dice{seed}
	roads, best := make([][5]Road, n), make([]u32, n)
	defer {
		delete(roads)
		delete(best)
	}
	for &out, i in roads {
		for &road in out[:4] {
			road = {roll(&d) % n, 1 + roll(&d) >> 24}
		}
		out[4] = {(u32(i) + 1) % n, 200}
	}
	slice.fill(best, max(u32))
	best[0] = 0
	queue: pq.Priority_Queue(Stop)
	pq.init(&queue, proc(a, b: Stop) -> bool {return a.far < b.far}, pq.default_swap_proc(Stop))
	defer pq.destroy(&queue)
	pq.push(&queue, Stop{})
	for stop in pq.pop_safe(&queue) {
		if stop.far > best[stop.at] {
			continue
		}
		for road in roads[stop.at] {
			far := stop.far + road.cost
			if far < best[road.to] {
				best[road.to] = far
				pq.push(&queue, Stop{far, road.to})
			}
		}
	}
	for far in best {
		total = total * 31 + far
	}
	return
}

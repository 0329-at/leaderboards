package jobs

import (
	"container/heap"
	"math"
)

type road struct{ to, cost uint32 }

type stop struct{ far, at uint32 }

type stops []stop

func (s stops) Len() int           { return len(s) }
func (s stops) Less(i, j int) bool { return s[i].far < s[j].far }
func (s stops) Swap(i, j int)      { s[i], s[j] = s[j], s[i] }
func (s *stops) Push(x any)        { *s = append(*s, x.(stop)) }
func (s *stops) Pop() any {
	last := (*s)[len(*s)-1]
	*s = (*s)[:len(*s)-1]
	return last
}

func route(seed, n uint32) uint32 {
	d := dice{seed}
	roads := make([][5]road, n)
	best := make([]uint32, n)
	for i := range roads {
		for k := range 4 {
			to := d.roll() % n
			roads[i][k] = road{to, 1 + d.roll()>>24}
		}
		roads[i][4] = road{(uint32(i) + 1) % n, 200}
		best[i] = math.MaxUint32
	}
	best[0] = 0
	queue := &stops{{0, 0}}
	for queue.Len() > 0 {
		s := heap.Pop(queue).(stop)
		if s.far > best[s.at] {
			continue
		}
		for _, r := range roads[s.at] {
			if far := s.far + r.cost; far < best[r.to] {
				best[r.to] = far
				heap.Push(queue, stop{far, r.to})
			}
		}
	}
	var total uint32
	for _, far := range best {
		total = total*31 + far
	}
	return total
}

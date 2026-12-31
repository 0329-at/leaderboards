package jobs

import "container/list"

type entry struct{ key, value uint32 }

type cache struct {
	room    int
	entries map[uint32]*list.Element
	order   *list.List // newest first
}

func (c *cache) get(key uint32) (uint32, bool) {
	at, ok := c.entries[key]
	if !ok {
		return 0, false
	}
	c.order.MoveToFront(at)
	return at.Value.(entry).value, true
}

func (c *cache) put(key, value uint32) {
	if c.order.Len() == c.room {
		oldest := c.order.Remove(c.order.Back()).(entry)
		delete(c.entries, oldest.key)
	}
	c.entries[key] = c.order.PushFront(entry{key, value})
}

func lru(seed, room, steps uint32) uint32 {
	d := dice{seed}
	c := cache{int(room), map[uint32]*list.Element{}, list.New()}
	var total uint32
	for range steps {
		x := d.roll()
		key := (x >> 8) % (room * 2)
		value, ok := c.get(key)
		if !ok {
			c.put(key, x)
			value = 1
		}
		total = total*31 + value
	}
	return total
}

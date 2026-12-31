package jobs

import (
	"bytes"
	"cmp"
	"slices"
)

type twig struct {
	count, id   uint32
	left, right *twig
}

func huffman(data []byte) *twig {
	var counts [256]uint32
	for _, b := range data {
		counts[b]++
	}
	var open []*twig
	for id, count := range counts {
		if count > 0 {
			open = append(open, &twig{count: count, id: uint32(id)})
		}
	}
	for id := uint32(256); len(open) > 1; id++ {
		slices.SortFunc(open, func(a, b *twig) int {
			return cmp.Or(cmp.Compare(b.count, a.count), cmp.Compare(b.id, a.id))
		})
		right, left := open[len(open)-2], open[len(open)-1]
		open = append(open[:len(open)-2], &twig{left.count + right.count, id, left, right})
	}
	return open[0]
}

type code struct{ bits, size uint32 }

func (t *twig) codes(c code, table *[256]code) {
	if t.left == nil {
		table[t.id] = c
		return
	}
	t.left.codes(code{c.bits << 1, c.size + 1}, table)
	t.right.codes(code{c.bits<<1 | 1, c.size + 1}, table)
}

func pack(data []byte, table *[256]code) (out []byte, total uint32) {
	var hold, held uint32
	for _, b := range data {
		c := table[b]
		hold = hold<<c.size | c.bits
		held += c.size
		total += c.size
		for held >= 8 {
			held -= 8
			out = append(out, byte(hold>>held))
		}
	}
	if held > 0 {
		out = append(out, byte(hold<<(8-held)))
	}
	return out, total
}

func unpack(packed []byte, total uint32, tree *twig) (out []byte) {
	at := tree
	for i := range total {
		if packed[i>>3]>>(7-i&7)&1 == 1 {
			at = at.right
		} else {
			at = at.left
		}
		if at.left == nil {
			out = append(out, byte(at.id))
			at = tree
		}
	}
	return out
}

func squeeze(seed, n uint32) uint32 {
	d := dice{seed}
	data := make([]byte, n)
	for i := range data {
		data[i] = byte(d.roll() & d.roll() >> 28)
	}
	tree := huffman(data)
	var table [256]code
	tree.codes(code{}, &table)
	packed, total := pack(data, &table)
	if !bytes.Equal(unpack(packed, total, tree), data) {
		return 0
	}
	return fnv(packed) ^ total
}

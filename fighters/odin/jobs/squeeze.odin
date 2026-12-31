package jobs

import pq "core:container/priority_queue"
import "core:slice"

Twig :: struct {
	count, id: u32,
	kids:      [2]^Twig,
}

Code :: struct {
	bits, size: u32,
}

huffman :: proc(data: []u8) -> ^Twig {
	counts: [256]u32
	for byte in data {
		counts[byte] += 1
	}
	open: pq.Priority_Queue(^Twig)
	pq.init(&open, proc(a, b: ^Twig) -> bool {
		return a.count < b.count || a.count == b.count && a.id < b.id
	}, pq.default_swap_proc(^Twig))
	defer pq.destroy(&open)
	for count, id in counts {
		if count > 0 {
			pq.push(&open, new_clone(Twig{count = count, id = u32(id)}, context.temp_allocator))
		}
	}
	for id := u32(256); pq.len(open) > 1; id += 1 {
		left, right := pq.pop(&open), pq.pop(&open)
		pq.push(&open, new_clone(Twig{left.count + right.count, id, {left, right}}, context.temp_allocator))
	}
	return pq.pop(&open)
}

codes :: proc(twig: ^Twig, code: Code, table: ^[256]Code) {
	if twig.kids[0] == nil {
		table[twig.id] = code
		return
	}
	for kid, bit in twig.kids {
		codes(kid, {code.bits << 1 | u32(bit), code.size + 1}, table)
	}
}

pack :: proc(data: []u8, table: ^[256]Code) -> (out: [dynamic]u8, total: u32) {
	hold, held: u32
	for byte in data {
		code := table[byte]
		hold = hold << code.size | code.bits
		held += code.size
		total += code.size
		for held >= 8 {
			held -= 8
			append(&out, u8(hold >> held))
		}
	}
	if held > 0 {
		append(&out, u8(hold << (8 - held)))
	}
	return
}

unpack :: proc(packed: []u8, total: u32, tree: ^Twig) -> (out: [dynamic]u8) {
	at := tree
	for i in 0 ..< total {
		at = at.kids[packed[i >> 3] >> (7 - i & 7) & 1]
		if at.kids[0] == nil {
			append(&out, u8(at.id))
			at = tree
		}
	}
	return
}

run_squeeze :: proc(seed, n, _: u32) -> u32 {
	d := Dice{seed}
	data := make([]u8, n)
	defer delete(data)
	for &byte in data {
		byte = u8((roll(&d) & roll(&d)) >> 28)
	}
	tree := huffman(data)
	table: [256]Code
	codes(tree, {}, &table)
	packed, total := pack(data, &table)
	defer delete(packed)
	back := unpack(packed[:], total, tree)
	defer delete(back)
	return fnv(string(packed[:])) ~ total if slice.equal(back[:], data) else 0
}

package jobs

import "core:math/bits"
import "core:reflect"
import "core:strconv"
import "core:strings"

PROGRAM :: `
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
`

Op :: enum {
	push,
	get,
	set,
	load,
	store,
	add,
	mul,
	xor,
	and,
	shr,
	rot,
	jump,
	halt,
}

Instruction :: struct {
	op:  Op,
	arg: u32,
}

assemble :: proc(text: string) -> (code: [dynamic]Instruction) {
	text := text
	for token in strings.fields_iterator(&text) {
		if arg, is_number := strconv.parse_uint(token, 10); is_number {
			code[len(code) - 1].arg = u32(arg)
		} else {
			op, known := reflect.enum_from_name(Op, token)
			assert(known)
			append(&code, Instruction{op = op})
		}
	}
	return
}

execute :: proc(code: []Instruction, start: [4]u32) -> u32 {
	slots := start
	memory: [256]u32
	stack: [64]u32
	top, at := 0, 0
	for {
		it := code[at]
		at += 1
		switch it.op {
		case .push:
			stack[top] = it.arg
			top += 1
		case .get:
			stack[top] = slots[it.arg]
			top += 1
		case .set:
			top -= 1
			slots[it.arg] = stack[top]
		case .load:
			stack[top - 1] = memory[stack[top - 1]]
		case .store:
			top -= 2
			memory[stack[top + 1]] = stack[top]
		case .add:
			top -= 1
			stack[top - 1] += stack[top]
		case .mul:
			top -= 1
			stack[top - 1] *= stack[top]
		case .xor:
			top -= 1
			stack[top - 1] ~= stack[top]
		case .and:
			top -= 1
			stack[top - 1] &= stack[top]
		case .shr:
			top -= 1
			stack[top - 1] >>= stack[top]
		case .rot:
			top -= 1
			stack[top - 1] = bits.rotate_left32(stack[top - 1], int(stack[top]))
		case .jump:
			top -= 1
			if stack[top] != 0 {
				at = int(it.arg)
			}
		case .halt:
			return slots[1]
		}
	}
}

run_vm :: proc(seed, loops, _: u32) -> u32 {
	code := assemble(PROGRAM)
	defer delete(code)
	return execute(code[:], {seed, 0, 0, loops})
}

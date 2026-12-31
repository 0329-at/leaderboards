module jobs

import math.bits

const program = '
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
'

enum Op {
	push
	get
	set
	load
	store
	add
	mul
	xor
	and
	shr
	rot
	jump
	halt
}

struct Instruction {
	op Op
mut:
	arg u32
}

fn assemble(text string) ![]Instruction {
	mut code := []Instruction{}
	for token in text.fields() {
		if token[0].is_digit() {
			code[code.len - 1].arg = token.u32()
		} else {
			code << Instruction{
				op: Op.from(token)!
			}
		}
	}
	return code
}

fn execute(code []Instruction, seed u32, loops u32) u32 {
	mut slots := [seed, 0, 0, loops]!
	mut memory := [256]u32{}
	mut stack := [64]u32{}
	mut top := 0
	mut at := 0
	for {
		instruction := code[at]
		at++
		match instruction.op {
			.push {
				stack[top] = instruction.arg
				top++
			}
			.get {
				stack[top] = slots[instruction.arg]
				top++
			}
			.set {
				top--
				slots[instruction.arg] = stack[top]
			}
			.load {
				stack[top - 1] = memory[stack[top - 1]]
			}
			.store {
				top -= 2
				memory[stack[top + 1]] = stack[top]
			}
			.add {
				top--
				stack[top - 1] += stack[top]
			}
			.mul {
				top--
				stack[top - 1] *= stack[top]
			}
			.xor {
				top--
				stack[top - 1] ^= stack[top]
			}
			.and {
				top--
				stack[top - 1] &= stack[top]
			}
			.shr {
				top--
				stack[top - 1] >>= stack[top]
			}
			.rot {
				top--
				stack[top - 1] = bits.rotate_left_32(stack[top - 1], int(stack[top]))
			}
			.jump {
				top--
				if stack[top] != 0 {
					at = int(instruction.arg)
				}
			}
			.halt {
				break
			}
		}
	}
	return slots[1]
}

fn vm(seed u32, loops u32) !u32 {
	return execute(assemble(program)!, seed, loops)
}

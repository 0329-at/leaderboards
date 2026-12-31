package jobs

import (
	"math/bits"
	"slices"
	"strconv"
	"strings"
)

const program = `
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
`

type op int

const (
	opPush op = iota
	opGet
	opSet
	opLoad
	opStore
	opAdd
	opMul
	opXor
	opAnd
	opShr
	opRot
	opJump
	opHalt
)

var opNames = []string{"push", "get", "set", "load", "store", "add", "mul", "xor", "and", "shr", "rot", "jump", "halt"}

type instruction struct {
	op  op
	arg uint32
}

func assemble(text string) []instruction {
	var code []instruction
	for _, token := range strings.Fields(text) {
		if arg, err := strconv.ParseUint(token, 10, 32); err == nil {
			code[len(code)-1].arg = uint32(arg)
		} else {
			code = append(code, instruction{op: op(slices.Index(opNames, token))})
		}
	}
	return code
}

func execute(code []instruction, slots []uint32) uint32 {
	var memory [256]uint32
	var stack [64]uint32
	top := 0
	for at := 0; ; {
		in := code[at]
		at++
		switch in.op {
		case opPush:
			stack[top] = in.arg
			top++
		case opGet:
			stack[top] = slots[in.arg]
			top++
		case opSet:
			top--
			slots[in.arg] = stack[top]
		case opLoad:
			stack[top-1] = memory[stack[top-1]]
		case opStore:
			top -= 2
			memory[stack[top+1]] = stack[top]
		case opAdd:
			top--
			stack[top-1] += stack[top]
		case opMul:
			top--
			stack[top-1] *= stack[top]
		case opXor:
			top--
			stack[top-1] ^= stack[top]
		case opAnd:
			top--
			stack[top-1] &= stack[top]
		case opShr:
			top--
			stack[top-1] >>= stack[top]
		case opRot:
			top--
			stack[top-1] = bits.RotateLeft32(stack[top-1], int(stack[top]))
		case opJump:
			top--
			if stack[top] != 0 {
				at = int(in.arg)
			}
		default:
			return slots[1]
		}
	}
}

func vm(seed, loops uint32) uint32 {
	return execute(assemble(program), []uint32{seed, 0, 0, loops})
}

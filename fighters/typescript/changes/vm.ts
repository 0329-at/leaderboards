const PROGRAM = `
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
`

const OPS = ['push', 'get', 'set', 'load', 'store', 'add', 'mul', 'xor', 'and', 'shr', 'rot', 'jump', 'halt']
const [PUSH, GET, SET, LOAD, STORE, ADD, MUL, XOR, AND, SHR, ROT, JUMP, HALT] = OPS.keys()

interface Instruction {
  op: number
  arg: number
}

const assemble = (text: string) => {
  const code: Instruction[] = []
  for (const token of text.trim().split(/\s+/)) {
    if (token[0] <= '9') code.at(-1)!.arg = Number(token) | 0
    else code.push({ op: OPS.indexOf(token), arg: 0 })
  }
  return code
}

const execute = (code: Instruction[], slots: Int32Array) => {
  const memory = new Int32Array(256)
  const stack = new Int32Array(64)
  let top = 0
  let at = 0
  for (;;) {
    const { op, arg } = code[at++]
    switch (op) {
      case PUSH: stack[top++] = arg; break
      case GET: stack[top++] = slots[arg]; break
      case SET: slots[arg] = stack[--top]; break
      case LOAD: stack[top - 1] = memory[stack[top - 1]]; break
      case STORE: top -= 2; memory[stack[top + 1]] = stack[top]; break
      case ADD: top--; stack[top - 1] += stack[top]; break
      case MUL: top--; stack[top - 1] = Math.imul(stack[top - 1], stack[top]); break
      case XOR: top--; stack[top - 1] ^= stack[top]; break
      case AND: top--; stack[top - 1] &= stack[top]; break
      case SHR: top--; stack[top - 1] >>>= stack[top]; break
      case ROT: top--; stack[top - 1] = stack[top - 1] << stack[top] | stack[top - 1] >>> -stack[top]; break
      case JUMP: if (stack[--top]) at = arg; break
      case HALT: return slots[1]
    }
  }
}

export const vm = (seed: number, loops: number) => execute(assemble(PROGRAM), Int32Array.of(seed, 0, 0, loops))

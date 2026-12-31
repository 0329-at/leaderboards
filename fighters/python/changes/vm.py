from enum import IntEnum, auto

from .kit import MASK

PROGRAM = """
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
"""


class Op(IntEnum):
    PUSH = auto()
    GET = auto()
    SET = auto()
    LOAD = auto()
    STORE = auto()
    ADD = auto()
    MUL = auto()
    XOR = auto()
    AND = auto()
    SHR = auto()
    ROT = auto()
    JUMP = auto()
    HALT = auto()


type Code = list[tuple[Op, int]]


def assemble(text: str) -> Code:
    code: Code = []
    for token in text.split():
        if token.isdigit():
            code[-1] = (code[-1][0], int(token))
        else:
            code.append((Op[token.upper()], 0))
    return code


def execute(code: Code, slots: list[int]) -> int:
    memory, stack, at = [0] * 256, [], 0
    while True:
        op, arg = code[at]
        at += 1
        if op == Op.PUSH:
            stack.append(arg)
        elif op == Op.GET:
            stack.append(slots[arg])
        elif op == Op.SET:
            slots[arg] = stack.pop()
        elif op == Op.LOAD:
            stack.append(memory[stack.pop()])
        elif op == Op.STORE:
            where = stack.pop()
            memory[where] = stack.pop()
        elif op == Op.JUMP:
            if stack.pop():
                at = arg
        elif op == Op.HALT:
            return slots[1]
        else:
            b, a = stack.pop(), stack.pop()
            if op == Op.ADD:
                a = a + b & MASK
            elif op == Op.MUL:
                a = a * b & MASK
            elif op == Op.XOR:
                a ^= b
            elif op == Op.AND:
                a &= b
            elif op == Op.ROT:
                a = (a << b | a >> 32 - b) & MASK
            else:
                a >>= b
            stack.append(a)


def run(seed: int, loops: int) -> int:
    return execute(assemble(PROGRAM), [seed, 0, 0, loops])

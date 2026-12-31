module jobs.vm;

import core.bitop : rol;
import std.array : split;
import std.ascii : isDigit;
import std.conv : to;

@safe:

enum program = "
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
";

enum Op {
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

struct Instruction {
    Op op;
    uint arg;
}

Instruction[] assemble(string text) {
    Instruction[] code;
    foreach (token; text.split) {
        if (token[0].isDigit)
            code[$ - 1].arg = token.to!uint;
        else
            code ~= Instruction(token.to!Op);
    }
    return code;
}

uint execute(const Instruction[] code, uint[] slots) {
    uint[256] memory;
    uint[64] stack;
    size_t top, at;
    while (true) {
        const now = code[at++];
        final switch (now.op) with (Op) {
            case push:
                stack[top++] = now.arg;
                break;
            case get:
                stack[top++] = slots[now.arg];
                break;
            case set:
                slots[now.arg] = stack[--top];
                break;
            case load:
                stack[top - 1] = memory[stack[top - 1]];
                break;
            case store:
                top -= 2;
                memory[stack[top + 1]] = stack[top];
                break;
            case add:
                top--;
                stack[top - 1] += stack[top];
                break;
            case mul:
                top--;
                stack[top - 1] *= stack[top];
                break;
            case xor:
                top--;
                stack[top - 1] ^= stack[top];
                break;
            case and:
                top--;
                stack[top - 1] &= stack[top];
                break;
            case shr:
                top--;
                stack[top - 1] >>= stack[top];
                break;
            case rot:
                top--;
                stack[top - 1] = rol(stack[top - 1], stack[top]);
                break;
            case jump:
                if (stack[--top])
                    at = now.arg;
                break;
            case halt:
                return slots[1];
        }
    }
}

uint run(uint seed, uint loops) {
    return assemble(program).execute([seed, 0, 0, loops]);
}

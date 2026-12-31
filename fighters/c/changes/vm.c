#include <stdio.h>
#include <string.h>

#include "kit.h"

static const char program[] =
    "get 0 push 1664525 mul push 1013904223 add set 0 "
    "get 0 push 13 shr push 255 and set 2 "
    "get 2 load get 0 xor push 5 rot get 2 store "
    "get 1 get 2 load add set 1 "
    "get 3 push 4294967295 add set 3 "
    "get 3 jump 0 halt ";

typedef enum { PUSH, GET, SET, LOAD, STORE, ADD, MUL, XOR, AND, SHR, ROT, JUMP, HALT, OPS } Op;
static const char *const names[OPS] = {"push", "get", "set", "load", "store", "add", "mul", "xor", "and", "shr", "rot", "jump", "halt"};

typedef struct {
    Op op;
    uint32_t arg;
} Step;

static void assemble(const char *text, Step *code) {
    char token[16];
    for (int used; sscanf(text, "%15s %n", token, &used) == 1; text += used) {
        if (token[0] <= '9') {
            sscanf(token, "%u", &code[-1].arg);
        } else {
            Op op = PUSH;
            while (op < HALT && strcmp(names[op], token)) op++;
            *code++ = (Step){op, 0};
        }
    }
}

static uint32_t execute(const Step *code, uint32_t *slots) {
    uint32_t memory[256] = {0}, stack[64], *top = stack;
    for (const Step *at = code;;) {
        Step step = *at++;
        switch (step.op) {
        case PUSH: *top++ = step.arg; break;
        case GET: *top++ = slots[step.arg]; break;
        case SET: slots[step.arg] = *--top; break;
        case LOAD: top[-1] = memory[top[-1]]; break;
        case STORE: top -= 2, memory[top[1]] = top[0]; break;
        case ADD: top--, top[-1] += *top; break;
        case MUL: top--, top[-1] *= *top; break;
        case XOR: top--, top[-1] ^= *top; break;
        case AND: top--, top[-1] &= *top; break;
        case SHR: top--, top[-1] >>= *top; break;
        case ROT: top--, top[-1] = top[-1] << *top | top[-1] >> (32 - *top); break;
        case JUMP: if (*--top) at = code + step.arg; break;
        default: return slots[1];
        }
    }
}

uint32_t vm(uint32_t seed, uint32_t loops, uint32_t unused) {
    (void)unused;
    Step code[64];
    assemble(program, code);
    return execute(code, (uint32_t[]){seed, 0, 0, loops});
}

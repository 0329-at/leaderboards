#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

static const char program[] =
    "get 0 push 1664525 mul push 1013904223 add set 0 "
    "get 0 push 13 shr push 255 and set 2 "
    "get 2 load get 0 xor push 5 rot get 2 store "
    "get 1 get 2 load add set 1 "
    "get 3 push 4294967295 add set 3 "
    "get 3 jump 0 halt ";

/* Those that take nothing off the stack, then those that take one value, then two. */
typedef enum { HALT, PUSH, GET, SET, LOAD, JUMP, STORE, ADD, MUL, XOR, AND, SHR, ROT, OPS } Op;
static const char *const names[OPS] = {"halt", "push", "get", "set", "load", "jump", "store", "add", "mul", "xor", "and", "shr", "rot"};

typedef struct {
    Op op;
    uint32_t arg;
} Step;

/* Each word is an instruction, and some have a number behind them. */
static void assemble(const char *text, Step *code) {
    char token[16], *end;
    for (int used; sscanf(text, "%15s%n", token, &used) == 1; text = end) {
        Op op = OPS - 1;
        while (op && strcmp(names[op], token) != 0) op--;
        *code++ = (Step){op, (uint32_t)strtoul(text + used, &end, 10)};
    }
}

static uint32_t execute(const Step *code, uint32_t *slots) {
    uint32_t memory[256] = {0}, stack[64] = {0}, top = 0;
    for (const Step *at = code;;) {
        Step step = *at++;
        assert(top < 64);
        assert(step.op < SET || top >= 1);
        assert(step.op < STORE || top >= 2);
        switch (step.op) {
        case PUSH: stack[top++] = step.arg; break;
        case GET: stack[top++] = slots[step.arg]; break;
        case SET: slots[step.arg] = stack[--top]; break;
        case LOAD: stack[top - 1] = memory[stack[top - 1]]; break;
        case STORE: top -= 2, memory[stack[top + 1]] = stack[top]; break;
        case ADD: top--, stack[top - 1] += stack[top]; break;
        case MUL: top--, stack[top - 1] *= stack[top]; break;
        case XOR: top--, stack[top - 1] ^= stack[top]; break;
        case AND: top--, stack[top - 1] &= stack[top]; break;
        case SHR: top--, stack[top - 1] >>= stack[top]; break;
        case ROT: top--, stack[top - 1] = stack[top - 1] << stack[top] | stack[top - 1] >> (32 - stack[top]); break;
        case JUMP: if (stack[--top]) at = code + step.arg; break;
        case HALT: case OPS: return slots[1];
        }
    }
}

uint32_t vm(uint32_t seed, uint32_t loops, uint32_t unused) {
    (void)unused;
    Step code[64] = {0};
    assemble(program, code);
    return execute(code, (uint32_t[]){seed, 0, 0, loops});
}

#include <algorithm>
#include <array>
#include <bit>
#include <sstream>
#include <string_view>
#include <vector>

#include "kit.h"

static const char program[] =
    "get 0 push 1664525 mul push 1013904223 add set 0 "
    "get 0 push 13 shr push 255 and set 2 "
    "get 2 load get 0 xor push 5 rot get 2 store "
    "get 1 get 2 load add set 1 "
    "get 3 push 4294967295 add set 3 "
    "get 3 jump 0 halt";

namespace {
/* The first four have a number behind them. */
enum Op { PUSH, GET, SET, JUMP, LOAD, STORE, ADD, MUL, XOR, AND, SHR, ROT, HALT };
constexpr std::string_view names[] = {"push", "get", "set", "jump", "load", "store", "add", "mul", "xor", "and", "shr", "rot", "halt"};

struct Step {
    Op op;
    uint32_t arg = 0;
};
}

static std::vector<Step> assemble(const std::string &text) {
    std::vector<Step> code;
    std::istringstream in(text);
    for (std::string name; in >> name;) {
        Step step{static_cast<Op>(std::ranges::find(names, name) - names)};
        if (step.op <= JUMP) in >> step.arg;
        code.push_back(step);
    }
    return code;
}

static uint32_t execute(const std::vector<Step> &code, std::array<uint32_t, 4> slots) {
    std::array<uint32_t, 256> memory{};
    std::array<uint32_t, 64> stack;
    size_t top = 0;
    auto pop = [&] { return stack[--top]; };
    auto push = [&](uint32_t value) { stack[top++] = value; };
    for (size_t at = 0;;) {
        auto [op, arg] = code[at++];
        switch (op) {
        case PUSH: push(arg); break;
        case GET: push(slots[arg]); break;
        case SET: slots[arg] = pop(); break;
        case JUMP: if (pop()) at = arg; break;
        case LOAD: push(memory[pop()]); break;
        case STORE: { auto to = pop(); memory[to] = pop(); break; }
        case ADD: push(pop() + pop()); break;
        case MUL: push(pop() * pop()); break;
        case XOR: push(pop() ^ pop()); break;
        case AND: push(pop() & pop()); break;
        case SHR: { auto by = pop(); push(pop() >> by); break; }
        case ROT: { auto by = pop(); push(std::rotl(pop(), static_cast<int>(by))); break; }
        case HALT: return slots[1];
        }
    }
}

uint32_t vm(uint32_t seed, uint32_t loops, uint32_t) { return execute(assemble(program), {seed, 0, 0, loops}); }

#include <memory>

#include "kit.h"

namespace {
struct Node {
    uint32_t value;
    std::unique_ptr<Node> left, right;

    Node(uint32_t depth, uint32_t x) : value(x) {
        if (!depth) return;
        left = std::make_unique<Node>(depth - 1, next(x));
        right = std::make_unique<Node>(depth - 1, next(x) + 1);
    }
    uint32_t sum() const { return left ? (left->sum() * 31 ^ right->sum()) + value : value; }
};
}

uint32_t trees(uint32_t seed, uint32_t depth, uint32_t rounds) {
    auto kept = std::make_unique<Node>(depth, seed);
    uint32_t total = 0;
    for (uint32_t r = 0; r < rounds; r++) total = total * 33 + std::make_unique<Node>(depth, seed + r)->sum();
    return total ^ kept->sum();
}

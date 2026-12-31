#include <array>
#include <deque>
#include <functional>
#include <queue>
#include <tuple>
#include <vector>

#include "kit.h"

using Bytes = std::vector<uint8_t>;

namespace {
struct Node {
    uint8_t byte;
    const Node *left = nullptr, *right = nullptr;
};

struct Code {
    uint32_t bits, size;
};
}

using Codes = std::array<Code, 256>;

/* The rarest node goes first, and the older one of two that are equally rare. */
static const Node *plant(const Bytes &data, std::deque<Node> &nodes) {
    std::array<uint32_t, 256> counts{};
    for (uint8_t byte : data) counts[byte]++;
    using Item = std::tuple<uint32_t, uint32_t, const Node *>;
    std::priority_queue<Item, std::vector<Item>, std::greater<>> open;
    uint32_t id = 0;
    for (; id < 256; id++)
        if (counts[id]) open.emplace(counts[id], id, &nodes.emplace_back(id));
    for (;; id++) {
        auto [few, old, left] = open.top();
        open.pop();
        if (open.empty()) return left;
        auto [more, young, right] = open.top();
        open.pop();
        open.emplace(few + more, id, &nodes.emplace_back(0, left, right));
    }
}

static void walk(const Node *node, Code code, Codes &codes) {
    if (!node->left) {
        codes[node->byte] = code;
        return;
    }
    walk(node->left, {code.bits << 1, code.size + 1}, codes);
    walk(node->right, {code.bits << 1 | 1, code.size + 1}, codes);
}

/* Returns the packed bytes and how many bits they hold. */
static std::pair<Bytes, uint32_t> pack(const Bytes &data, const Codes &codes) {
    Bytes out;
    uint32_t hold = 0, held = 0, total = 0;
    for (uint8_t byte : data) {
        auto [bits, size] = codes[byte];
        hold = hold << size | bits;
        held += size;
        total += size;
        while (held >= 8) out.push_back(hold >> (held -= 8));
    }
    if (held) out.push_back(hold << (8 - held));
    return {out, total};
}

static Bytes unpack(const Bytes &packed, uint32_t total, const Node *tree) {
    Bytes out;
    const Node *node = tree;
    for (uint32_t i = 0; i < total; i++) {
        node = packed[i >> 3] >> (7 - (i & 7)) & 1 ? node->right : node->left;
        if (node->left) continue;
        out.push_back(node->byte);
        node = tree;
    }
    return out;
}

uint32_t squeeze(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    Bytes data(n);
    for (uint8_t &byte : data) {
        uint32_t first = dice.roll();
        byte = (first & dice.roll()) >> 28;
    }
    std::deque<Node> nodes;
    const Node *tree = plant(data, nodes);
    Codes codes{};
    walk(tree, {}, codes);
    auto [packed, total] = pack(data, codes);
    return unpack(packed, total, tree) == data ? fnv(packed) ^ total : 0;
}

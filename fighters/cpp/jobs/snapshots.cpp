#include <deque>
#include <vector>

#include "kit.h"

namespace {
struct Node {
    uint32_t key;
    const Node *left = nullptr, *right = nullptr;
};

/* Versions share nodes, so the forest owns all of them. A deque never moves what is in it. */
class Forest {
    std::deque<Node> nodes;

public:
    /* Returns a new tree and leaves the old one as it was. */
    const Node *insert(const Node *node, uint32_t key) {
        if (!node) return &nodes.emplace_back(key);
        if (key < node->key) return &nodes.emplace_back(node->key, insert(node->left, key), node->right);
        if (key > node->key) return &nodes.emplace_back(node->key, node->left, insert(node->right, key));
        return node;
    }
};
}

uint32_t snapshots(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    Forest forest;
    std::vector<const Node *> versions;
    const Node *tree = nullptr;
    for (uint32_t i = 0; i < n; i++) versions.push_back(tree = forest.insert(tree, dice.roll() >> 12));
    uint32_t total = 0;
    while (n--) {
        const Node *node = versions[dice.roll() % versions.size()];
        uint32_t key = dice.roll() >> 12, last = 0;
        while (node && last != key) {
            last = node->key;
            node = key < last ? node->left : node->right;
        }
        total = total * 31 + last;
    }
    return total;
}

#include <stdlib.h>

#include "kit.h"

typedef struct Node {
    struct Node *left, *right;
    uint32_t value;
} Node;

static Node *make(uint32_t depth, uint32_t x) {
    Node *node = need(sizeof *node);
    *node = (Node){NULL, NULL, x};
    if (depth) {
        node->left = make(depth - 1, next(x));
        node->right = make(depth - 1, next(x) + 1);
    }
    return node;
}

static uint32_t sum(const Node *node) {
    return node->left ? (sum(node->left) * 31 ^ sum(node->right)) + node->value : node->value;
}

static void drop(Node *node) {
    if (node->left) {
        drop(node->left);
        drop(node->right);
    }
    free(node);
}

uint32_t trees(uint32_t seed, uint32_t depth, uint32_t rounds) {
    Node *kept = make(depth, seed);
    uint32_t total = 0;
    for (uint32_t r = 0; r < rounds; r++) {
        Node *tree = make(depth, seed + r);
        total = total * 33 + sum(tree);
        drop(tree);
    }
    total ^= sum(kept);
    drop(kept);
    return total;
}

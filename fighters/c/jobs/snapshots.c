#include <stdlib.h>

#include "kit.h"

typedef struct Node {
    uint32_t key;
    const struct Node *left, *right;
} Node;

/* Versions share nodes, so all of them live in blocks that are freed together. */
typedef struct Block {
    struct Block *before;
    uint32_t used;
    Node nodes[1000];
} Block;

static const Node *make(Block **pool, uint32_t key, const Node *left, const Node *right) {
    if (!*pool || (*pool)->used == 1000) {
        Block *block = need(sizeof *block);
        block->before = *pool;
        block->used = 0;
        *pool = block;
    }
    Node *node = &(*pool)->nodes[(*pool)->used++];
    *node = (Node){key, left, right};
    return node;
}

/* Returns a new tree and leaves the old one as it was. */
static const Node *insert(Block **pool, const Node *node, uint32_t key) {
    if (!node) return make(pool, key, NULL, NULL);
    if (key < node->key) return make(pool, node->key, insert(pool, node->left, key), node->right);
    if (key > node->key) return make(pool, node->key, node->left, insert(pool, node->right, key));
    return node;
}

uint32_t snapshots(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    Block *pool = NULL;
    const Node **versions = need(n * sizeof *versions), *tree = NULL;
    for (uint32_t i = 0; i < n; i++) versions[i] = tree = insert(&pool, tree, roll(&dice) >> 12);
    uint32_t total = 0;
    for (uint32_t i = 0; i < n; i++) {
        const Node *node = versions[roll(&dice) % n];
        uint32_t key = roll(&dice) >> 12, last = 0;
        while (node && last != key) {
            last = node->key;
            node = key < last ? node->left : node->right;
        }
        total = total * 31 + last;
    }
    while (pool) {
        Block *before = pool->before;
        free(pool);
        pool = before;
    }
    free(versions);
    return total;
}

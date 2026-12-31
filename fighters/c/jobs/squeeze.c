#include <assert.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

typedef struct Node {
    uint32_t count, id;
    const struct Node *left, *right;
} Node;

typedef struct {
    uint32_t bits, size;
} Code;

/* The rarest node comes last. Older nodes break ties. */
static int by_count(const void *a, const void *b) {
    const Node *p = *(const Node *const *)a, *q = *(const Node *const *)b;
    if (p->count != q->count) return p->count < q->count ? 1 : -1;
    return p->id < q->id ? 1 : -1;
}

static const Node *plant(const uint8_t *data, uint32_t n, Node *nodes) {
    const Node *open[256];
    uint32_t len = 0;
    for (uint32_t i = 0; i < 256; i++) nodes[i] = (Node){0, i, NULL, NULL};
    for (uint32_t i = 0; i < n; i++) nodes[data[i]].count++;
    for (uint32_t i = 0; i < 256; i++)
        if (nodes[i].count) open[len++] = &nodes[i];
    for (uint32_t id = 256; len > 1; id++) {
        qsort(open, len, sizeof *open, by_count);
        const Node *left = open[--len], *right = open[--len];
        nodes[id] = (Node){left->count + right->count, id, left, right};
        open[len++] = &nodes[id];
    }
    assert(len == 1);
    return open[0];
}

static void codes(const Node *node, Code code, Code *table) {
    if (!node->left) {
        table[node->id] = code;
        return;
    }
    codes(node->left, (Code){code.bits << 1, code.size + 1}, table);
    codes(node->right, (Code){code.bits << 1 | 1, code.size + 1}, table);
}

static uint32_t pack(const uint8_t *data, uint32_t n, const Code *table, uint8_t *out) {
    uint32_t hold = 0, held = 0, total = 0;
    for (uint32_t i = 0; i < n; i++) {
        Code code = table[data[i]];
        hold = hold << code.size | code.bits;
        held += code.size;
        total += code.size;
        while (held >= 8) *out++ = (uint8_t)(hold >> (held -= 8));
    }
    if (held) *out = (uint8_t)(hold << (8 - held));
    return total;
}

static void unpack(const uint8_t *packed, uint32_t total, const Node *tree, uint8_t *out) {
    const Node *node = tree;
    for (uint32_t i = 0; i < total; i++) {
        node = packed[i >> 3] >> (7 - (i & 7)) & 1 ? node->right : node->left;
        if (node->left) continue;
        *out++ = (uint8_t)node->id;
        node = tree;
    }
}

uint32_t squeeze(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    uint8_t *data = need(n), *packed = need(n * 2 + 1), *back = need(n);
    for (uint32_t i = 0; i < n; i++) {
        uint32_t first = roll(&dice);
        data[i] = (uint8_t)((first & roll(&dice)) >> 28);
    }
    Node nodes[512];
    Code table[256];
    const Node *tree = plant(data, n, nodes);
    codes(tree, (Code){0, 0}, table);
    uint32_t total = pack(data, n, table, packed);
    unpack(packed, total, tree, back);
    uint32_t answer = memcmp(data, back, n) ? 0 : fnv(packed, (total + 7) / 8) ^ total;
    free(data);
    free(packed);
    free(back);
    return answer;
}

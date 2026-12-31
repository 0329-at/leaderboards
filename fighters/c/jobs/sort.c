#include <stdlib.h>

#include "kit.h"

typedef struct {
    uint32_t key, id;
} Record;

/* qsort may reorder equal records, so the id settles ties. */
static int by_key(const void *a, const void *b) {
    const Record *p = a, *q = b;
    if (p->key != q->key) return p->key < q->key ? -1 : 1;
    return p->id < q->id ? -1 : p->id > q->id;
}

uint32_t sort(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    Record *items = need(n * sizeof *items);
    for (uint32_t i = 0; i < n; i++) items[i] = (Record){roll(&dice) >> 20, i};
    qsort(items, n, sizeof *items, by_key);
    uint32_t total = 0;
    for (uint32_t i = 0; i < n; i++) total = total * 31 + (items[i].id ^ items[i].key);
    free(items);
    return total;
}

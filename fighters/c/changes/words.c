#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include <uthash.h>

#include "kit.h"

typedef struct {
    char word[8];
    uint32_t count;
    UT_hash_handle hh;
} Entry;

static int by_count(const Entry *a, const Entry *b) {
    if (a->count != b->count) return a->count > b->count ? -1 : 1;
    return strcmp(a->word, b->word);
}

uint32_t words(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    Entry *counts = NULL, *entry, *after;
    while (n--) {
        char text[8];
        size_t len = word(&dice, text);
        assert(len < sizeof text);
        HASH_FIND(hh, counts, text, len, entry);
        if (!entry) {
            entry = need(sizeof *entry);
            memcpy(entry->word, text, len + 1);
            entry->count = 0;
            HASH_ADD(hh, counts, word, len, entry);
        }
        entry->count++;
    }
    HASH_SORT(counts, by_count);
    uint32_t total = 0, rank = 0;
    entry = counts;
    HASH_CLEAR(hh, counts);
    for (; entry; entry = after) {
        if (rank++ < 10) total = total * 31 + fnv(entry->word, strlen(entry->word)) + entry->count;
        after = entry->hh.next;
        free(entry);
    }
    return total;
}

#include <assert.h>
#include <stdlib.h>
#include <uthash.h>

#include "kit.h"

typedef struct {
    uint32_t key, value;
    UT_hash_handle hh;
} Entry;

/* uthash keeps entries in the order they were added, so the oldest comes first. */
typedef struct {
    uint32_t room;
    Entry *entries;
} Cache;

static Entry *get(Cache *cache, uint32_t key) {
    Entry *entry;
    HASH_FIND(hh, cache->entries, &key, sizeof key, entry);
    if (entry) {
        HASH_DEL(cache->entries, entry);
        HASH_ADD(hh, cache->entries, key, sizeof key, entry);
    }
    return entry;
}

static void put_in(Cache *cache, uint32_t key, uint32_t value) {
    if (HASH_COUNT(cache->entries) == cache->room) {
        Entry *oldest = cache->entries;
        assert(!oldest->hh.prev);
        HASH_DEL(cache->entries, oldest);
        free(oldest);
    }
    Entry *entry = need(sizeof *entry);
    entry->key = key;
    entry->value = value;
    HASH_ADD(hh, cache->entries, key, sizeof key, entry);
}

uint32_t lru(uint32_t dice, uint32_t room, uint32_t steps) {
    Cache cache = {room, NULL};
    uint32_t total = 0;
    while (steps--) {
        uint32_t x = roll(&dice), key = (x >> 8) % (room * 2);
        Entry *entry = get(&cache, key);
        if (!entry) put_in(&cache, key, x);
        total = total * 31 + (entry ? entry->value : 1);
    }
    Entry *entry = cache.entries, *after;
    HASH_CLEAR(hh, cache.entries);
    for (; entry; entry = after) {
        after = entry->hh.next;
        free(entry);
    }
    return total;
}

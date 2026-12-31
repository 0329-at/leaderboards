#ifndef KIT_H
#define KIT_H

#include <stddef.h>
#include <stdint.h>

typedef uint32_t Job(uint32_t seed, uint32_t a, uint32_t b);
Job base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix;
Job nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words;

static inline uint32_t next(uint32_t x) { return x * 1664525u + 1013904223u; }
static inline uint32_t roll(uint32_t *dice) { return *dice = next(*dice); }

/* Writes 3 to 6 letters and a zero, and returns the length. */
size_t word(uint32_t *dice, char *out);
uint32_t fnv(const void *data, size_t size);

/* Memory, or the end of the program. */
void *need(size_t size);
void *zeros(size_t count, size_t size);
void *grow(void *old, size_t size);

/* Text that grows as needed and always ends in a zero. */
typedef struct {
    char *at;
    size_t len, room;
} Text;
Text blank(void);
void put(Text *text, const char *data, size_t size);
void say(Text *text, const char *format, ...) __attribute__((format(printf, 2, 3)));

#endif

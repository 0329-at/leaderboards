#include "kit.h"

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

size_t word(uint32_t *dice, char *out) {
    size_t len = 3 + (roll(dice) >> 30);
    for (size_t i = 0; i < len; i++) out[i] = (char)('a' + (roll(dice) >> 24 & 15));
    out[len] = 0;
    return len;
}

uint32_t fnv(const void *data, size_t size) {
    uint32_t h = 2166136261u;
    for (const uint8_t *at = data; size--; at++) h = (h ^ *at) * 16777619u;
    return h;
}

static void *sure(void *memory) {
    if (!memory) {
        fputs("out of memory\n", stderr);
        exit(1);
    }
    return memory;
}

void *need(size_t size) { return sure(malloc(size)); }
void *zeros(size_t count, size_t size) { return sure(calloc(count, size)); }
void *grow(void *old, size_t size) { return sure(realloc(old, size)); }

static void reserve(Text *text, size_t size) {
    if (text->len + size < text->room) return;
    text->room = (text->len + size + 32) * 2;
    text->at = grow(text->at, text->room);
}

Text blank(void) {
    Text text = {0};
    put(&text, "", 0);
    return text;
}

void put(Text *text, const char *data, size_t size) {
    reserve(text, size);
    memcpy(text->at + text->len, data, size);
    text->len += size;
    text->at[text->len] = 0;
}

void say(Text *text, const char *format, ...) {
    va_list args, again;
    va_start(args, format);
    va_copy(again, args);
    int size = vsnprintf(NULL, 0, format, args);
    reserve(text, (size_t)size);
    text->len += (size_t)vsnprintf(text->at + text->len, (size_t)size + 1, format, again);
    va_end(again);
    va_end(args);
}

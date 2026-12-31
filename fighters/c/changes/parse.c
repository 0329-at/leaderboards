#include <stdbool.h>
#include <stdlib.h>

#include "kit.h"

static Text sheet(uint32_t dice, uint32_t terms) {
    Text text = blank();
    uint32_t open = 0;
    for (uint32_t i = 0; i < terms; i++) {
        if (i) say(&text, " %c ", "+-*/"[roll(&dice) >> 28 & 3]);
        if (roll(&dice) >> 30 == 0 && open < 8) put(&text, "(", 1), open++;
        uint32_t value = roll(&dice);
        if (value >> 28) say(&text, "%u", value >> 8 & 65535);
        else put(&text, "x", 1);
        if (roll(&dice) >> 30 == 0 && open) put(&text, ")", 1), open--;
    }
    while (open--) put(&text, ")", 1);
    return text;
}

typedef struct {
    const char *at;
    uint32_t x;
    bool failed;
} Parser;

/* Skips blanks and returns the next character, or 0 at the end. */
static char peek(Parser *p) {
    while (*p->at == ' ') p->at++;
    return *p->at;
}

static uint32_t expression(Parser *p);

static uint32_t factor(Parser *p) {
    uint32_t value = 0;
    char c = peek(p);
    if (c == 'x') {
        p->at++;
        return p->x;
    }
    if (c == '(') {
        p->at++;
        value = expression(p);
        peek(p);
        p->at++;
        return value;
    }
    while (*p->at >= '0' && *p->at <= '9') value = value * 10 + (uint32_t)(*p->at++ - '0');
    return value;
}

static uint32_t term(Parser *p) {
    uint32_t value = factor(p);
    for (char c = peek(p); c == '*' || c == '/'; c = peek(p)) {
        p->at++;
        uint32_t by = factor(p);
        if (c == '*') value *= by;
        else if (by) value /= by;
        else p->failed = true;
    }
    return value;
}

static uint32_t expression(Parser *p) {
    uint32_t value = term(p);
    for (char c = peek(p); c == '+' || c == '-'; c = peek(p)) {
        p->at++;
        value = c == '+' ? value + term(p) : value - term(p);
    }
    return value;
}

uint32_t parse(uint32_t seed, uint32_t terms, uint32_t rounds) {
    Text text = sheet(seed, terms);
    uint32_t total = 0;
    for (uint32_t r = 0; r < rounds; r++) {
        Parser parser = {text.at, seed + r, false};
        uint32_t value = expression(&parser);
        total = total * 33 + (parser.failed ? 57005 : value);
    }
    free(text.at);
    return total;
}

#include <stdlib.h>

#include "kit.h"

typedef struct Shape {
    uint32_t (*hit)(struct Shape *, uint32_t);
    uint32_t state;
} Shape;

static uint32_t add(Shape *s, uint32_t x) { return (s->state += x) >> 3; }
static uint32_t scale(Shape *s, uint32_t x) { return (s->state = (s->state ^ x) * 31) >> 5; }
static uint32_t turn(Shape *s, uint32_t x) { return s->state = (s->state << 5 | s->state >> 27) + x; }
static uint32_t count(Shape *s, uint32_t x) { return ++s->state * x; }
static uint32_t mix_in(Shape *s, uint32_t x) { return (s->state = (s->state + x) ^ s->state >> 7) >> 1; }

static uint32_t (*const kinds[])(Shape *, uint32_t) = {add, scale, turn, count, mix_in};

uint32_t shapes(uint32_t x, uint32_t steps, uint32_t unused) {
    (void)unused;
    Shape *all[1024];
    for (int i = 0; i < 1024; i++) {
        x = next(x);
        all[i] = need(sizeof(Shape));
        *all[i] = (Shape){kinds[x % 5], x};
    }
    while (steps--) {
        Shape *s = all[x >> 12 & 1023];
        x = next(x) ^ s->hit(s, x);
    }
    for (int i = 0; i < 1024; i++) {
        x = x * 33 + all[i]->hit(all[i], 1);
        free(all[i]);
    }
    return x;
}

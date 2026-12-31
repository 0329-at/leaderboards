#include <assert.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

typedef struct {
    uint32_t to, cost;
} Road;

typedef struct {
    uint32_t far, at;
} Stop;

/* A binary heap with the nearest stop on top. */
typedef struct {
    Stop *stops;
    uint32_t len, room;
} Heap;

static void push(Heap *heap, Stop stop) {
    if (heap->len == heap->room) heap->stops = grow(heap->stops, (heap->room = heap->room * 2 + 64) * sizeof(Stop));
    uint32_t i = heap->len++;
    for (; i && stop.far < heap->stops[(i - 1) / 2].far; i = (i - 1) / 2) heap->stops[i] = heap->stops[(i - 1) / 2];
    heap->stops[i] = stop;
}

static Stop pop(Heap *heap) {
    Stop first = heap->stops[0], last = heap->stops[--heap->len];
    uint32_t i = 0, down;
    while ((down = 2 * i + 1) < heap->len) {
        if (down + 1 < heap->len && heap->stops[down + 1].far < heap->stops[down].far) down++;
        if (heap->stops[down].far >= last.far) break;
        heap->stops[i] = heap->stops[down];
        i = down;
    }
    heap->stops[i] = last;
    return first;
}

uint32_t route(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    assert(n > 0);
    Road(*roads)[5] = need(n * sizeof *roads);
    for (uint32_t i = 0; i < n; i++) {
        for (int k = 0; k < 4; k++) {
            uint32_t to = roll(&dice) % n;
            roads[i][k] = (Road){to, 1 + (roll(&dice) >> 24)};
        }
        roads[i][4] = (Road){(i + 1) % n, 200};
    }
    uint32_t *best = need(n * sizeof *best), total = 0;
    memset(best, 255, n * sizeof *best);
    best[0] = 0;
    Heap queue = {0};
    push(&queue, (Stop){0, 0});
    while (queue.len) {
        Stop stop = pop(&queue);
        if (stop.far > best[stop.at]) continue;
        for (Road *road = roads[stop.at]; road < roads[stop.at] + 5; road++) {
            uint32_t far = stop.far + road->cost;
            if (far >= best[road->to]) continue;
            best[road->to] = far;
            push(&queue, (Stop){far, road->to});
        }
    }
    for (uint32_t i = 0; i < n; i++) total = total * 31 + best[i];
    free(queue.stops);
    free(best);
    free(roads);
    return total;
}

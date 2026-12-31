#include <stdlib.h>

#include "kit.h"

static void step(const uint8_t *grid, uint8_t *out, size_t size) {
    for (size_t y = 0; y < size; y++) {
        const uint8_t *row = grid + y * size;
        const uint8_t *above = grid + (y ? y - 1 : size - 1) * size, *below = grid + (y + 1) % size * size;
        for (size_t x = 0; x < size; x++) {
            size_t left = x ? x - 1 : size - 1, right = x + 1 < size ? x + 1 : 0;
            int near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right];
            out[y * size + x] = near == 3 || (near == 2 && row[x]);
        }
    }
}

uint32_t life(uint32_t dice, uint32_t width, uint32_t rounds) {
    const size_t size = width;
    uint8_t *grid = zeros(size, size), *next = zeros(size, size), *swap;
    for (size_t i = 0; i < size * size; i++) grid[i] = roll(&dice) >> 30 == 0;
    while (rounds--) {
        step(grid, next, size);
        swap = grid, grid = next, next = swap;
    }
    uint32_t total = 0;
    for (size_t i = 0; i < size * size; i++) total = total * 31 + grid[i];
    free(grid);
    free(next);
    return total;
}

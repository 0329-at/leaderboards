#include <utility>
#include <vector>

#include "kit.h"

using Grid = std::vector<uint8_t>;

static void step(const Grid &grid, Grid &out, size_t size) {
    for (size_t y = 0; y < size; y++) {
        const uint8_t *row = &grid[y * size], *above = &grid[(y ? y - 1 : size - 1) * size], *below = &grid[(y + 1) % size * size];
        for (size_t x = 0; x < size; x++) {
            size_t left = x ? x - 1 : size - 1, right = x + 1 < size ? x + 1 : 0;
            int near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right];
            out[y * size + x] = near == 3 || (near == 2 && row[x]);
        }
    }
}

uint32_t life(uint32_t seed, uint32_t size, uint32_t rounds) {
    Dice dice{seed};
    Grid grid(size * size), after(size * size);
    for (uint8_t &cell : grid) cell = dice.roll() >> 30 == 0;
    while (rounds--) {
        step(grid, after, size);
        std::swap(grid, after);
    }
    uint32_t total = 0;
    for (uint8_t cell : grid) total = total * 31 + cell;
    return total;
}

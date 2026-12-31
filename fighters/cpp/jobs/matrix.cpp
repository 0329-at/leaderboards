#include <numeric>
#include <vector>

#include "kit.h"

static std::vector<double> square(Dice &dice, uint32_t n) {
    std::vector<double> cells(n * n);
    for (double &cell : cells) cell = (dice.roll() >> 8) % 1000;
    return cells;
}

uint32_t matrix(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    auto a = square(dice, n), b = square(dice, n), turned = b;
    for (uint32_t i = 0; i < n; i++)
        for (uint32_t j = 0; j < n; j++) turned[j * n + i] = b[i * n + j];
    uint32_t total = 0;
    for (auto row = a.begin(); row != a.end(); row += n)
        for (auto column = turned.begin(); column != turned.end(); column += n)
            total = total * 31 + static_cast<uint32_t>(std::transform_reduce(row, row + n, column, 0.0));
    return total;
}

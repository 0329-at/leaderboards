#include <stdlib.h>

#include "kit.h"

static double *square(uint32_t *dice, uint32_t n) {
    double *cells = need(sizeof(double) * n * n);
    for (uint32_t i = 0; i < n; i++)
        for (uint32_t j = 0; j < n; j++) cells[i * n + j] = (roll(dice) >> 8) % 1000;
    return cells;
}

uint32_t matrix(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    double *a = square(&dice, n), *b = square(&dice, n), *turned = need(sizeof(double) * n * n);
    for (uint32_t i = 0; i < n; i++)
        for (uint32_t j = 0; j < n; j++) turned[j * n + i] = b[i * n + j];
    uint32_t total = 0;
    for (uint32_t i = 0; i < n; i++)
        for (uint32_t j = 0; j < n; j++) {
            double cell = 0;
            for (uint32_t k = 0; k < n; k++) cell += a[i * n + k] * turned[j * n + k];
            total = total * 31 + (uint32_t)cell;
        }
    free(a);
    free(b);
    free(turned);
    return total;
}

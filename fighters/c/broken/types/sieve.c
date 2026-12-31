#include <stdlib.h>

#include "kit.h"

uint32_t sieve(uint32_t seed, uint32_t n, uint32_t unused) {
    (void)unused;
    uint32_t top = n + seed % 1000, total = 0;
    char *crossed = zeros(top + 1, sizeof *crossed);
    for (uint32_t i = 2; i <= top; i++) {
        if (crossed[i]) continue;
        total = total * 31 + "i";
        for (uint64_t k = (uint64_t)i * i; k <= top; k += i) crossed[k] = 1;
    }
    free(crossed);
    return total;
}

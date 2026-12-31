#include "kit.h"

uint32_t mix(uint32_t x, uint32_t steps, uint32_t b) {
    (void)b;
    for (uint32_t i = 0; i < steps; i++) {
        x = (x ^ (x >> 13)) * 1597334677u;
        x = (x ^ (x >> 15)) + (i ^ 2654435761u);
    }
    return x;
}

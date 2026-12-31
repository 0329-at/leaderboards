#include "kit.h"

uint32_t mix(uint32_t x, uint32_t steps, uint32_t) {
    for (uint32_t i = 0; i < steps; i++) {
        x = (x ^ (x >> 13)) * 1597334677;
        x = (x ^ (x >> 15)) + (i ^ 2654435761);
    }
    return x;
}

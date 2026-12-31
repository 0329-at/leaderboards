#include <gmpxx.h>

#include "kit.h"

static mpz_class product(Dice &dice, uint32_t n) {
    mpz_class out = 1;
    while (n--) out *= dice.roll() | 1;
    return out;
}

uint32_t bigint(uint32_t seed, uint32_t n, uint32_t rounds) {
    Dice dice{seed};
    uint32_t total = 0;
    while (rounds--) {
        mpz_class a = product(dice, n), b = product(dice, n);
        a *= b + 1;
        total = total * 31 + fnv(a.get_str());
    }
    return total;
}

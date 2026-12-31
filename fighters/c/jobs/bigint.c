#include <gmp.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

static void product(mpz_t out, uint32_t *dice, uint32_t n) {
    mpz_set_ui(out, 1);
    while (n--) mpz_mul_ui(out, out, roll(dice) | 1);
}

uint32_t bigint(uint32_t dice, uint32_t n, uint32_t rounds) {
    uint32_t total = 0;
    mpz_t a, b;
    mpz_inits(a, b, NULL);
    while (rounds--) {
        product(a, &dice, n);
        product(b, &dice, n);
        mpz_add_ui(b, b, 1);
        mpz_mul(a, a, b);
        char *text = mpz_get_str(NULL, 10, a);
        total = total * 31 + fnv(text, strlen(text));
        free(text);
    }
    mpz_clears(a, b, NULL);
    return total;
}

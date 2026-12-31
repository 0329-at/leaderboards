#include <openssl/sha.h>
#include <stdlib.h>

#include "kit.h"

uint32_t digest(uint32_t dice, uint32_t n, uint32_t rounds) {
    uint8_t *data = need(n + 1), hash[SHA256_DIGEST_LENGTH];
    for (uint32_t i = 0; i < n; i++) data[i] = (uint8_t)(roll(&dice) >> 24);
    SHA256(data, n, hash);
    while (rounds--) SHA256(hash, sizeof hash, hash);
    free(data);
    return (uint32_t)hash[0] << 24 | hash[1] << 16 | hash[2] << 8 | hash[3];
}

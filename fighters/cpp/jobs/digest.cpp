#include <openssl/sha.h>

#include <array>
#include <vector>

#include "kit.h"

uint32_t digest(uint32_t seed, uint32_t n, uint32_t rounds) {
    Dice dice{seed};
    std::vector<uint8_t> data(n);
    for (uint8_t &byte : data) byte = dice.roll() >> 24;
    std::array<uint8_t, SHA256_DIGEST_LENGTH> hash;
    SHA256(data.data(), data.size(), hash.data());
    while (rounds--) SHA256(hash.data(), hash.size(), hash.data());
    return uint32_t{hash[0]} << 24 | hash[1] << 16 | hash[2] << 8 | hash[3];
}

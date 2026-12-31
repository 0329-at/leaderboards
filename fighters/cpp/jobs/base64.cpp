#include <openssl/evp.h>

#include <vector>

#include "kit.h"

uint32_t base64(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    std::vector<uint8_t> data(n);
    for (uint8_t &byte : data) byte = dice.roll() >> 24;
    std::vector<uint8_t> text((n + 2) / 3 * 4 + 1), back((n + 2) / 3 * 3);
    text.resize(EVP_EncodeBlock(text.data(), data.data(), static_cast<int>(n)));
    EVP_DecodeBlock(back.data(), text.data(), static_cast<int>(text.size()));
    back.resize(n);
    return back == data ? fnv(text) : 0;
}

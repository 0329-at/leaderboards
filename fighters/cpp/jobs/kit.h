#pragma once

#include <cstdint>
#include <string>

using Job = uint32_t(uint32_t seed, uint32_t a, uint32_t b);
Job base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix;
Job nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words;

inline uint32_t next(uint32_t x) { return x * 1664525 + 1013904223; }

struct Dice {
    uint32_t x;

    uint32_t roll() { return x = next(x); }
    std::string word();
};

uint32_t fnv(const auto &bytes) {
    uint32_t h = 2166136261;
    for (uint8_t byte : bytes) h = (h ^ byte) * 16777619;
    return h;
}

#include <unordered_map>

#include "kit.h"

uint32_t words(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    std::unordered_map<std::string, uint32_t> counts;
    while (n--) counts[dice.word()]++;
    uint32_t total = 0;
    for (const auto &[word, count] : counts) total += fnv(word) * count * count;
    return total ^ static_cast<uint32_t>(counts.size());
}

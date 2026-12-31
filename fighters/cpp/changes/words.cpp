#include <algorithm>
#include <ranges>
#include <unordered_map>
#include <vector>

#include "kit.h"

uint32_t words(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    std::unordered_map<std::string, uint32_t> counts;
    while (n--) counts[dice.word()]++;
    std::vector<std::pair<std::string, uint32_t>> top(counts.begin(), counts.end());
    std::ranges::sort(top, {}, [](const auto &entry) { return std::pair(~entry.second, entry.first); });
    uint32_t total = 0;
    for (const auto &[word, count] : top | std::views::take(10)) total = total * 31 + fnv(word) + count;
    return total;
}

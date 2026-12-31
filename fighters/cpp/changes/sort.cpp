#include <algorithm>
#include <vector>

#include "kit.h"

namespace {
struct Record {
    uint32_t key, id;
};
}

uint32_t sort(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    std::vector<Record> records;
    for (uint32_t i = 0; i < n; i++) records.push_back({dice.roll() >> 20, i});
    std::ranges::sort(records, {}, [](Record r) { return std::pair(r.key, ~r.id); });
    uint32_t total = 0;
    for (auto [key, id] : records) total = total * 31 + (id ^ key);
    return total;
}

#include <array>
#include <functional>
#include <queue>
#include <vector>

#include "kit.h"

namespace {
struct Road {
    uint32_t to, cost;
};
}

uint32_t route(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    std::vector<std::array<Road, 5>> roads(n);
    for (uint32_t i = 0; i < n; i++) {
        for (Road &road : roads[i]) {
            if (&road == &roads[i].back()) road = {(i + 1) % n, 200};
            else road = {dice.roll() % n, 1 + (dice.roll() >> 24)};
        }
    }
    std::vector<uint32_t> best(n, UINT32_MAX);
    best[0] = 0;
    using Stop = std::pair<uint32_t, uint32_t>;
    std::priority_queue<Stop, std::vector<Stop>, std::greater<>> queue;
    queue.emplace(0, 0);
    while (!queue.empty()) {
        auto [far, at] = queue.top();
        queue.pop();
        if (far > best[at]) continue;
        for (auto [to, cost] : roads[at]) {
            if (far + cost >= best[to]) continue;
            best[to] = far + cost;
            queue.emplace(best[to], to);
        }
    }
    uint32_t total = 0;
    for (uint32_t far : best) total = total * 31 + far;
    return total;
}

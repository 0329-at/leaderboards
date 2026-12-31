#include <chrono>
#include <format>
#include <sstream>

#include "kit.h"

uint32_t dates(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    uint32_t total = 0;
    while (n--) {
        std::chrono::sys_days day{std::chrono::days{dice.roll() % 40000}}, back;
        std::string text = std::format("{:%F %u}", day);
        std::istringstream(text) >> std::chrono::parse("%F", back);
        if (back != day) return 0;
        total = total * 31 + fnv(text);
    }
    return total;
}

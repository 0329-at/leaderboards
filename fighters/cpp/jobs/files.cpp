#include <filesystem>
#include <fstream>

#include "kit.h"

uint32_t files(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    const std::filesystem::path path = "chore.txt";
    std::ofstream out(path);
    while (n--) out << dice.word() << '\n';
    out.close();
    uint32_t total = 0;
    std::ifstream in(path);
    for (std::string line; std::getline(in, line);) total = total * 31 + fnv(line);
    std::filesystem::remove(path);
    return total;
}

#include <format>
#include <iostream>
#include <sstream>
#include <unordered_map>

#include "jobs/kit.h"

static const std::unordered_map<std::string, Job *> jobs = {
    {"base64", base64}, {"bigint", bigint}, {"csv", csv}, {"dates", dates}, {"digest", digest}, {"files", files},
    {"json", json}, {"life", life}, {"lru", lru}, {"markdown", markdown}, {"matrix", matrix}, {"mix", mix},
    {"nbody", nbody}, {"parse", parse}, {"regex", regex}, {"route", route}, {"shapes", shapes}, {"sieve", sieve},
    {"snapshots", snapshots}, {"sort", sort}, {"squeeze", squeeze}, {"trees", trees}, {"vm", vm}, {"words", words},
};

int main() {
    for (std::string line; std::getline(std::cin, line);) {
        std::istringstream in(line);
        std::string name;
        uint32_t seed = 0, a = 0, b = 0;
        in >> name >> seed >> a >> b;
        std::cout << std::format("{:08x}", jobs.at(name)(seed, a, b)) << std::endl;
    }
}

#include <nlohmann/json.hpp>
#include <vector>

#include "kit.h"

namespace {
struct Person {
    uint32_t id;
    std::string name;
    uint32_t score;
    bool good;
    std::vector<std::string> tags;
};
NLOHMANN_DEFINE_TYPE_NON_INTRUSIVE(Person, id, name, score, good, tags)
}

uint32_t json(uint32_t seed, uint32_t n, uint32_t) {
    Dice dice{seed};
    std::vector<Person> people;
    for (uint32_t id = 0; id < n; id++) {
        people.push_back({id, dice.word(), dice.roll() >> 12, dice.roll() >> 31 == 1, std::vector<std::string>(dice.roll() >> 30)});
        for (std::string &tag : people.back().tags) tag = dice.word();
    }
    std::string text = nlohmann::json(people).dump();
    uint32_t total = 0;
    for (const Person &p : nlohmann::json::parse(text).get<std::vector<Person>>())
        total = total * 31 + p.id + static_cast<uint32_t>(p.name.size() + p.tags.size()) + (p.good ? p.score : 0);
    return total;
}

#include <list>
#include <optional>
#include <unordered_map>

#include "kit.h"

namespace {
struct Entry {
    uint32_t key, value, since;
};

/* The entry used last comes first. */
class Cache {
    size_t room;
    std::list<Entry> entries;
    std::unordered_map<uint32_t, std::list<Entry>::iterator> places;

public:
    explicit Cache(size_t room) : room(room) {}

    std::optional<uint32_t> get(uint32_t key, uint32_t now) {
        auto found = places.find(key);
        if (found == places.end()) return {};
        if (now - found->second->since >= room) {
            entries.erase(found->second);
            places.erase(found);
            return {};
        }
        entries.splice(entries.begin(), entries, found->second);
        return found->second->value;
    }

    void put(uint32_t key, uint32_t value, uint32_t now) {
        if (entries.size() == room) {
            places.erase(entries.back().key);
            entries.pop_back();
        }
        entries.push_front({key, value, now});
        places[key] = entries.begin();
    }
};
}

uint32_t lru(uint32_t seed, uint32_t room, uint32_t steps) {
    Dice dice{seed};
    Cache cache(room);
    uint32_t total = 0;
    for (uint32_t now = 0; now < steps; now++) {
        uint32_t x = dice.roll(), key = (x >> 8) % (room * 2);
        auto value = cache.get(key, now);
        if (!value) cache.put(key, x, now);
        total = total * 31 + value.value_or(1);
    }
    return total;
}

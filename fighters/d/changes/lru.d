module jobs.lru;

import std.container : DList;
import std.range : take;
import std.typecons : Nullable, nullable;

import jobs.kit;

@safe:

struct Entry {
    uint key, value, since;
}

struct Cache {
    uint room;
    DList!Entry order; // newest first
    DList!Entry.Range[uint] entries;

    Nullable!uint get(uint key, uint now) {
        auto found = key in entries;
        if (!found)
            return typeof(return).init;
        auto entry = found.front;
        order.linearRemove(take(*found, 1));
        if (now - entry.since >= room) {
            entries.remove(key);
            return typeof(return).init;
        }
        order.insertFront(entry);
        *found = order[];
        return entry.value.nullable;
    }

    void put(uint key, uint value, uint now) {
        if (entries.length == room) {
            entries.remove(order.back.key);
            order.removeBack();
        }
        order.insertFront(Entry(key, value, now));
        entries[key] = order[];
    }
}

uint run(uint seed, uint room, uint steps) {
    auto dice = Dice(seed);
    auto cache = Cache(room);
    uint total;
    foreach (now; 0 .. steps) {
        const x = dice.roll, key = (x >> 8) % (room * 2);
        const value = cache.get(key, now);
        if (value.isNull)
            cache.put(key, x, now);
        total = total * 31 + value.get(1);
    }
    return total;
}

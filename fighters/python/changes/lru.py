from collections import OrderedDict

from .kit import MASK, Dice


class Cache:
    def __init__(self, room):
        self.room, self.entries = room, OrderedDict()

    def get(self, key, now):
        if key not in self.entries:
            return None
        value, since = self.entries[key]
        if now - since >= self.room:
            del self.entries[key]
            return None
        self.entries.move_to_end(key)
        return value

    def put(self, key, value, now):
        if len(self.entries) == self.room:
            self.entries.popitem(last=False)
        self.entries[key] = value, now


def run(seed, room, steps):
    dice, cache, total = Dice(seed), Cache(room), 0
    for now in range(steps):
        x = dice.roll()
        key = (x >> 8) % (room * 2)
        value = cache.get(key, now)
        if value is None:
            cache.put(key, x, now)
            value = 1
        total = total * 31 + value & MASK
    return total

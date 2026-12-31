from collections import OrderedDict

from .kit import MASK, Dice


class Cache:
    def __init__(self, room):
        self.room, self.entries = room, OrderedDict()

    def get(self, key):
        if key not in self.entries:
            return None
        self.entries.move_to_end(key)
        return self.entries[key]

    def put(self, key, value):
        if len(self.entries) == self.room:
            self.entries.popitem(last=False)
        self.entries[key] = value


def run(seed, room, steps):
    dice, cache, total = Dice(seed), Cache(room), 0
    for _ in range(steps):
        x = dice.roll()
        key = (x >> 8) % (room * 2)
        value = cache.get(key)
        if value is None:
            cache.put(key, x)
            value = 1
        total = total * 31 + value & MASK
    return total

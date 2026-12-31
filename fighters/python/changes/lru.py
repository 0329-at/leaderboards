from collections import OrderedDict

from .kit import MASK, Dice


class Cache:
    def __init__(self, room: int) -> None:
        self.room = room
        self.entries: OrderedDict[int, tuple[int, int]] = OrderedDict()

    def get(self, key: int, now: int) -> int | None:
        if key not in self.entries:
            return None
        value, since = self.entries[key]
        if now - since >= self.room:
            del self.entries[key]
            return None
        self.entries.move_to_end(key)
        return value

    def put(self, key: int, value: int, now: int) -> None:
        if len(self.entries) == self.room:
            self.entries.popitem(last=False)
        self.entries[key] = value, now


def run(seed: int, room: int, steps: int) -> int:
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

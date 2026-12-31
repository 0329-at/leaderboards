MASK = 0xFFFFFFFF


class Dice:
    __slots__ = ("x",)

    def __init__(self, seed: int) -> None:
        self.x = seed

    def roll(self) -> int:
        self.x = (self.x * 1664525 + 1013904223) & MASK
        return self.x

    def word(self) -> str:
        return "".join(["abcdefghijklmnop"[self.roll() >> 24 & 15] for _ in range(3 + (self.roll() >> 30))])


def fnv(data: bytes) -> int:
    h = 2166136261
    for byte in data:
        h = (h ^ byte) * 16777619 & MASK
    return h

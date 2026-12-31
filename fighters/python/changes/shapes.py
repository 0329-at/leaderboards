from .kit import MASK, Dice


class Shape:
    __slots__ = ("state",)

    def __init__(self, state: int) -> None:
        self.state = state


class Adder(Shape):
    __slots__ = ()

    def hit(self, x: int) -> int:
        self.state = self.state + x & MASK
        return self.state >> 3


class Scaler(Shape):
    __slots__ = ()

    def hit(self, x: int) -> int:
        self.state = (self.state ^ x) * 31 & MASK
        return self.state >> 5


class Turner(Shape):
    __slots__ = ()

    def hit(self, x: int) -> int:
        self.state = (self.state << 5 | self.state >> 27) + x & MASK
        return self.state


class Counter(Shape):
    __slots__ = ()

    def hit(self, x: int) -> int:
        self.state = self.state + 1 & MASK
        return self.state * x & MASK


class Mixer(Shape):
    __slots__ = ()

    def hit(self, x: int) -> int:
        self.state = (self.state + x & MASK) ^ self.state >> 7
        return self.state >> 1


KINDS = (Adder, Scaler, Turner, Counter, Mixer)


def run(seed: int, steps: int) -> int:
    dice = Dice(seed)
    shapes = [KINDS[x % 5](x) for x in (dice.roll() for _ in range(1024))]
    x = dice.x
    for _ in range(steps):
        x = (x * 1664525 + 1013904223 & MASK) ^ shapes[x >> 12 & 1023].hit(x)
    for shape in shapes:
        x = x * 33 + shape.hit(1) & MASK
    return x

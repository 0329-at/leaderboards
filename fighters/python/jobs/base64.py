from base64 import b64decode, b64encode

from .kit import Dice, fnv


def run(seed: int, n: int) -> int:
    dice = Dice(seed)
    data = bytes(dice.roll() >> 24 for _ in range(n))
    text = b64encode(data)
    return fnv(text) if b64decode(text) == data else 0

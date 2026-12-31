from hashlib import sha256

from .kit import Dice


def run(seed: int, n: int, rounds: int) -> int:
    dice = Dice(seed)
    data = sha256(bytes(dice.roll() >> 24 for _ in range(n))).digest()
    for _ in range(rounds):
        data = sha256(data).digest()
    return int.from_bytes(data[:4], "big")

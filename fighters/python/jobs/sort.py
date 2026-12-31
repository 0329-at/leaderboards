from operator import attrgetter
from typing import NamedTuple

from .kit import MASK, Dice


class Record(NamedTuple):
    key: int
    id: int


def run(seed: int, n: int) -> int:
    dice, total = Dice(seed), 0
    records = [Record(dice.roll() >> 20, i) for i in range(n)]
    records.sort(key=attrgetter("key"))
    for record in records:
        total = total * 31 + (record.id ^ record.key) & MASK
    return total
